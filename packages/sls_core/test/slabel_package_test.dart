import 'dart:convert';
import 'dart:typed_data';

import 'package:archive/archive.dart';
import 'package:sls_core/sls_core.dart';
import 'package:test/test.dart';

import 'fixtures.dart';

final png = Uint8List.fromList([0x89, 0x50, 0x4E, 0x47, 1, 2, 3, 4, 5]);

Uint8List rezip(Uint8List zip, void Function(Map<String, List<int>> files) edit) {
  final a = ZipDecoder().decodeBytes(zip);
  final files = {for (final f in a.files) f.name: f.readBytes()!.toList()};
  edit(files);
  final out = Archive();
  files.forEach((k, v) => out.add(ArchiveFile.bytes(k, v)));
  return ZipEncoder().encodeBytes(out);
}

void main() {
  const pkg = SlabelPackage();
  final asset = LabelAsset(bytes: png, mime: 'image/png');
  final doc = sampleDoc().copyWith(
    elements: [
      ...sampleDoc().elements,
      ImageElement(common('img'), assetId: asset.id),
    ],
  );

  test('encode/decode round trip with assets', () {
    final bytes = pkg.encode(doc, assets: [asset]);
    final back = pkg.decode(bytes);
    expect(back.document, doc);
    expect(back.assets.keys, [asset.id]);
    expect(back.assets[asset.id]!.bytes, png);
  });
  test('unused assets are not packed; missing assets refused', () {
    final bytes = pkg.encode(sampleDoc(), assets: [asset]);
    expect(pkg.decode(bytes).assets, isEmpty);
    expect(() => pkg.encode(doc), throwsArgumentError);
  });
  test('encode refuses invalid documents', () {
    expect(
      () => pkg.encode(sampleDoc().copyWith(name: '')),
      throwsA(isA<DocumentValidationException>()),
    );
  });
  test('tampered document is rejected', () {
    final bytes = rezip(pkg.encode(doc, assets: [asset]), (f) {
      final s = utf8.decode(f['document.json']!).replaceFirst('ملصق تجريبي', 'ملصق معدل!');
      f['document.json'] = utf8.encode(s);
    });
    expect(
      () => pkg.decode(bytes),
      throwsA(isA<SlabelIntegrityException>().having((e) => e.reason, 'r', contains('mismatch'))),
    );
  });
  test('tampered asset is rejected', () {
    final bytes = rezip(pkg.encode(doc, assets: [asset]), (f) {
      f['assets/${asset.id}'] = [...png]..[5] = 99;
    });
    expect(
      () => pkg.decode(bytes),
      throwsA(isA<SlabelIntegrityException>().having((e) => e.reason, 'r', contains('checksum'))),
    );
  });
  test('extra, missing and unsafe entries rejected', () {
    final base = pkg.encode(doc, assets: [asset]);
    expect(
      () => pkg.decode(rezip(base, (f) => f['evil.exe'] = [1])),
      throwsA(isA<SlabelIntegrityException>()),
    );
    expect(
      () => pkg.decode(rezip(base, (f) => f.remove('manifest.json'))),
      throwsA(isA<SlabelIntegrityException>()),
    );
    expect(
      () => pkg.decode(rezip(base, (f) => f['../x'] = [1])),
      throwsA(isA<SlabelIntegrityException>()),
    );
    expect(
      () => pkg.decode(rezip(base, (f) => f.remove('assets/${asset.id}'))),
      throwsA(isA<SlabelIntegrityException>()),
    );
  });
  test('non-zip and bad manifest rejected', () {
    expect(() => pkg.decode([1, 2, 3, 4]), throwsA(isA<SlabelIntegrityException>()));
    final bytes = rezip(pkg.encode(doc, assets: [asset]), (f) {
      final m = jsonDecode(utf8.decode(f['manifest.json']!)) as Map;
      m['format'] = 'other';
      f['manifest.json'] = utf8.encode(jsonEncode(m));
    });
    expect(() => pkg.decode(bytes), throwsA(isA<SlabelIntegrityException>()));
  });
  test('disallowed mime rejected', () {
    final bytes = rezip(pkg.encode(doc, assets: [asset]), (f) {
      final m = jsonDecode(utf8.decode(f['manifest.json']!)) as Map;
      ((m['assets'] as List).first as Map)['mime'] = 'application/x-msdownload';
      f['manifest.json'] = utf8.encode(jsonEncode(m));
    });
    expect(
      () => pkg.decode(bytes),
      throwsA(isA<SlabelIntegrityException>().having((e) => e.reason, 'r', contains('mime'))),
    );
  });
  test('asset id is sha256 of bytes', () {
    expect(asset.id, sha256Hex(png));
    expect(asset.id, hasLength(64));
  });
}
