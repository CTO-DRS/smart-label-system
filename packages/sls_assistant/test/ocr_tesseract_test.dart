import 'dart:async';
import 'dart:io';

import 'package:crypto/crypto.dart';
import 'package:sls_assistant/sls_assistant.dart';
import 'package:sls_core/sls_core.dart';
import 'package:test/test.dart';

/// Serves fixed bodies per URL; counts requests.
class FakeHttp implements PackHttp {
  FakeHttp(this.bodies, {this.status = 200, this.chunk = 7});
  final Map<String, List<int>> bodies;
  final int status, chunk;
  final requests = <String>[];
  @override
  Future<PackHttpResponse> get(Uri url) async {
    requests.add(url.toString());
    final b = bodies[url.toString()] ?? const <int>[];
    Stream<List<int>> s() async* {
      for (var i = 0; i < b.length; i += chunk) {
        yield b.sublist(i, i + chunk > b.length ? b.length : i + chunk);
      }
    }

    return PackHttpResponse(status, s());
  }
}

List<int> bytes(String s) => s.codeUnits;

OcrPackFile file(String name, String body, {String? hash}) => OcrPackFile(
  name: name,
  url: 'https://example.test/$name',
  bytes: body.length,
  sha256: hash ?? sha256.convert(bytes(body)).toString(),
);

void main() {
  group('Tesseract lines → blocks → label', () {
    const lines = [
      OcrLine('حليب طازج', OcrRect(100, 40, 500, 80), confidence: 0.91, block: 0),
      OcrLine('كامل الدسم', OcrRect(120, 130, 420, 70), confidence: 0.55, block: 0),
      OcrLine('٥٫٥٠ ر.س', OcrRect(600, 260, 250, 60), confidence: 0.88, block: 1),
      OcrLine('  ', OcrRect(0, 0, 10, 10), confidence: 0.1, block: 2),
      OcrLine('1 L', OcrRect(100, 260, 120, 40), confidence: 0.93, block: 3),
    ];

    test('groups by block, joins lines, keeps the lowest confidence', () {
      final b = blocksFromLines(lines);
      expect(b, hasLength(3), reason: 'the blank line is dropped');
      expect(b[0].text, 'حليب طازج\nكامل الدسم');
      expect(b[0].lines, 2);
      expect(b[0].lineHeight, 75);
      expect(b[0].confidence, 0.55);
      expect(b[0].rect.left, 100);
      expect(b[0].rect.bottom, 200);
    });

    test('fromMap converts 0..100 confidence', () {
      final l = OcrLine.fromMap({
        'text': 'x',
        'left': 1,
        'top': 2,
        'width': 3,
        'height': 4,
        'confidence': 87.5,
        'block': 2,
      });
      expect(l.confidence, 0.875);
      expect(l.block, 2);
    });

    test('Arabic name, Arabic-Indic price, low-confidence block marked', () {
      final scan = OcrScan(imageWidth: 1000, imageHeight: 400, blocks: blocksFromLines(lines));
      final r = mapOcrToLabel(scan, id: 'a', widthHmm: 5000, heightHmm: 3000);
      final byName = {for (final e in r.document.elements) e.name: e};
      expect((byName['اسم']! as TextElement).text, 'حليب طازج\nكامل الدسم');
      expect((byName['سعر']! as TextElement).text, '٥٫٥٠ ر.س');
      expect(r.lowConfidence, {byName['اسم']!.id});
    });

    test('ML Kit blocks (no confidence) are never marked', () {
      const scan = OcrScan(
        imageWidth: 100,
        imageHeight: 100,
        blocks: [OcrTextBlock('Milk', OcrRect(0, 0, 50, 20), lineHeight: 20)],
      );
      expect(mapOcrToLabel(scan, id: 'b', widthHmm: 4000, heightHmm: 3000).lowConfidence, isEmpty);
    });

    test('Arabic-Indic GTIN digits become an EAN-13 element', () {
      const scan = OcrScan(
        imageWidth: 100,
        imageHeight: 100,
        blocks: [OcrTextBlock('٦٢٨١٠٠٧٠٣١٢٣٣', OcrRect(0, 0, 80, 20), lineHeight: 20)],
      );
      final d = mapOcrToLabel(scan, id: 'c', widthHmm: 4000, heightHmm: 3000).document;
      expect(d.elements.single, isA<BarcodeElement>());
      expect((d.elements.single as BarcodeElement).data, '6281007031233');
    });
  });

  group('OcrPackManager', () {
    late Directory root;
    setUp(() async => root = await Directory.systemTemp.createTemp('pack'));
    tearDown(() async => root.delete(recursive: true));

    OcrPack pack(List<OcrPackFile> f) => OcrPack(id: 't', languages: 'ara+eng', files: f);

    test('real pack is pinned: ara+eng, ~5.3 MB, sha-256 hex', () {
      expect(arabicOcrPack.languages, 'ara+eng');
      expect(arabicOcrPack.totalBytes, 5545144);
      for (final f in arabicOcrPack.files) {
        expect(f.sha256, matches(RegExp(r'^[0-9a-f]{64}$')));
        expect(f.url, contains(tessdataFastCommit));
      }
    });

    test('installs, verifies, reports progress and skips installed files', () async {
      final a = file('ara.traineddata', 'arabic-model-bytes'), e = file('eng.traineddata', 'eng');
      final http = FakeHttp({a.url: bytes('arabic-model-bytes'), e.url: bytes('eng')});
      final m = OcrPackManager(root: root, http: http, pack: pack([a, e]));
      expect(await m.state(), OcrPackState.notInstalled);
      final seen = <int>[];
      await m.install(onProgress: (d, t) => seen.add(d));
      expect(seen.last, a.bytes + e.bytes);
      expect(await m.state(), OcrPackState.installed);
      expect(
        File('${root.path}/tessdata/ara.traineddata').readAsStringSync(),
        'arabic-model-bytes',
      );
      expect(m.dataPath, root.path);
      expect(await m.verify(), isTrue);
      await m.install();
      expect(http.requests, hasLength(2), reason: 'nothing downloaded twice');
    });

    test('checksum mismatch leaves nothing behind', () async {
      final a = file('ara.traineddata', 'good', hash: 'f' * 64);
      final m = OcrPackManager(root: root, http: FakeHttp({a.url: bytes('good')}), pack: pack([a]));
      await expectLater(
        m.install(),
        throwsA(isA<OcrPackException>().having((x) => x.code, 'code', 'checksum')),
      );
      expect(await m.state(), OcrPackState.notInstalled);
      expect(Directory('${root.path}/tessdata').listSync(), isEmpty);
    });

    test('short or long bodies fail with size; HTTP errors with http_<code>', () async {
      final a = file('ara.traineddata', 'twelve-bytes');
      final short = OcrPackManager(
        root: root,
        http: FakeHttp({a.url: bytes('short')}),
        pack: pack([a]),
      );
      await expectLater(
        short.install(),
        throwsA(isA<OcrPackException>().having((x) => x.code, 'c', 'size')),
      );
      final long = OcrPackManager(
        root: root,
        http: FakeHttp({a.url: bytes('twelve-bytes+more')}),
        pack: pack([a]),
      );
      await expectLater(
        long.install(),
        throwsA(isA<OcrPackException>().having((x) => x.code, 'c', 'size')),
      );
      final nf = OcrPackManager(root: root, http: FakeHttp({}, status: 404), pack: pack([a]));
      await expectLater(
        nf.install(),
        throwsA(isA<OcrPackException>().having((x) => x.code, 'c', 'http_404')),
      );
    });

    test('cancel stops the download; partial state when one file is in', () async {
      final a = file('ara.traineddata', 'aaaa'), e = file('eng.traineddata', 'e' * 50);
      final m = OcrPackManager(
        root: root,
        http: FakeHttp({a.url: bytes('aaaa'), e.url: bytes('e' * 50)}),
        pack: pack([a, e]),
      );
      final c = OcrCancel();
      await expectLater(
        m.install(cancel: c, onProgress: (d, t) => c.cancelled = d > a.bytes),
        throwsA(isA<OcrPackException>().having((x) => x.code, 'c', 'cancelled')),
      );
      expect(await m.state(), OcrPackState.partial);
    });

    test('verify drops a corrupted file; remove deletes the pack', () async {
      final a = file('ara.traineddata', 'model');
      final m = OcrPackManager(
        root: root,
        http: FakeHttp({a.url: bytes('model')}),
        pack: pack([a]),
      );
      await m.install();
      File('${root.path}/tessdata/ara.traineddata').writeAsStringSync('MODEL');
      expect(await m.verify(), isFalse);
      expect(await m.state(), OcrPackState.notInstalled);
      await m.install();
      await m.remove();
      expect(await m.state(), OcrPackState.notInstalled);
    });
  });
}
