import 'dart:io';

import 'package:crypto/crypto.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:sls_app/features/ocr/ocr_engine.dart';
import 'package:sls_app/features/ocr/photo_text_reader.dart';
import 'package:sls_assistant/sls_assistant.dart';

import '../smart/smart_test_utils.dart';
import '../v040/ocr_test.dart' show FakeReader, shelfTag;
import '../widgets/harness.dart';

/// A shop label as Tesseract would report it: Arabic name (one doubtful
/// line), Arabic-Indic price, English word.
final arabicTag = OcrScan(
  imageWidth: 1000,
  imageHeight: 600,
  blocks: blocksFromLines(const [
    OcrLine('تمر سكري فاخر', OcrRect(100, 40, 700, 110), confidence: 0.93, block: 0),
    OcrLine('٢٥٫٠٠ ر.س', OcrRect(560, 330, 330, 90), confidence: 0.58, block: 1),
    OcrLine('Dates 1 kg', OcrRect(100, 200, 380, 60), confidence: 0.9, block: 2),
  ]),
);

class FakeHttp implements PackHttp {
  FakeHttp(this.bodies);
  final Map<String, List<int>> bodies;
  @override
  Future<PackHttpResponse> get(Uri url) async =>
      PackHttpResponse(200, Stream.value(bodies[url.toString()] ?? const []));
}

OcrPack testPack() {
  OcrPackFile f(String n, String body) => OcrPackFile(
    name: n,
    url: 'https://example.test/$n',
    bytes: body.length,
    sha256: sha256.convert(body.codeUnits).toString(),
  );
  return OcrPack(id: 't', languages: 'ara+eng', files: [f('ara.traineddata', 'ARA'), f('eng.traineddata', 'ENG')]);
}

/// The pack manager uses real file I/O, which completes on the real event
/// loop while widget tests run under a fake clock. Each I/O step needs one
/// real turn plus one pump, so alternate them until [finder] shows (bounded;
/// fails with the finder's own message if it never does).
Future<void> pumpUntilIo(WidgetTester t, Finder finder, {int turns = 200}) async {
  for (var i = 0; i < turns && finder.evaluate().isEmpty; i++) {
    await t.runAsync(() => Future<void>.delayed(const Duration(milliseconds: 2)));
    await t.pump();
  }
  expect(finder, findsOneWidget);
}

void main() {
  test('engine resolution: auto uses Tesseract only when the pack is installed', () {
    for (final (choice, installed, supported, want) in [
      (OcrEngineChoice.auto, false, true, OcrEngine.mlkit),
      (OcrEngineChoice.auto, true, true, OcrEngine.tesseract),
      (OcrEngineChoice.auto, true, false, OcrEngine.mlkit),
      (OcrEngineChoice.mlkit, true, true, OcrEngine.mlkit),
      (OcrEngineChoice.tesseract, false, true, OcrEngine.mlkit),
      (OcrEngineChoice.tesseract, true, true, OcrEngine.tesseract),
    ]) {
      expect(resolveOcrEngine(choice, packInstalled: installed, supported: supported), want);
    }
  });

  testWidgets('download the Arabic pack, then auto reads Arabic and marks doubtful text', (t) async {
    final root = (await t.runAsync(() => Directory.systemTemp.createTemp('ocr')))!;
    final pack = testPack();
    final manager = OcrPackManager(
      root: root,
      http: FakeHttp({for (final f in pack.files) f.url: f.name.substring(0, 3).toUpperCase().codeUnits}),
      pack: pack,
    );
    final latin = FakeReader(shelfTag), arabic = FakeReader(arabicTag);
    final db = await pumpApp(
      t,
      size: const Size(412, 915),
      overrides: [
        photoTextReaderProvider.overrideWithValue(latin),
        tesseractSupportedProvider.overrideWithValue(true),
        ocrPackManagerProvider.overrideWith((ref) async => manager),
        tesseractReaderProvider.overrideWith((ref) async => arabic),
      ],
    );
    await t.tap(find.byKey(const Key('create-fab')).first);
    await settle(t);
    await tapKey(t, 'create-photo');
    await t.runAsync(() => Future<void>.delayed(const Duration(milliseconds: 50)));
    await settle(t);
    expect(find.byKey(const Key('ocr-latin-note')), findsOneWidget);
    expect(find.byKey(const Key('ocr-engine-card')), findsOneWidget);
    expect(find.textContaining('غير مثبتة'), findsOneWidget);
    await t.tap(find.byKey(const Key('ocr-pack-download')));
    await pumpUntilIo(t, find.textContaining('مثبتة ('));
    await settle(t);
    expect(find.byKey(const Key('ocr-arabic-note')), findsOneWidget);
    expect(find.byKey(const Key('ocr-pack-remove')), findsOneWidget);
    await tapKey(t, 'ocr-gallery');
    expect(arabic.camera, isFalse);
    expect(latin.camera, isNull, reason: 'auto picked Tesseract');
    expect(find.byKey(const Key('ocr-low-count')), findsOneWidget);
    await t.scrollUntilVisible(
      find.textContaining('ثقة منخفضة — راجع'),
      300,
      scrollable: find.byType(Scrollable).last,
    );
    expect(find.text('تمر سكري فاخر'), findsOneWidget);
    expect(find.textContaining('سعر · ثقة منخفضة'), findsOneWidget);
    await disposeApp(t, db);
    await t.runAsync(() => root.delete(recursive: true));
  });

  testWidgets('choosing «لاتيني سريع» keeps ML Kit even with the pack installed', (t) async {
    final root = (await t.runAsync(() => Directory.systemTemp.createTemp('ocr')))!;
    final pack = testPack();
    final manager = OcrPackManager(
      root: root,
      http: FakeHttp({for (final f in pack.files) f.url: f.name.substring(0, 3).toUpperCase().codeUnits}),
      pack: pack,
    );
    await t.runAsync(() => manager.install());
    final latin = FakeReader(shelfTag), arabic = FakeReader(arabicTag);
    final db = await pumpApp(
      t,
      size: const Size(412, 915),
      overrides: [
        photoTextReaderProvider.overrideWithValue(latin),
        tesseractSupportedProvider.overrideWithValue(true),
        ocrPackManagerProvider.overrideWith((ref) async => manager),
        tesseractReaderProvider.overrideWith((ref) async => arabic),
      ],
    );
    await t.tap(find.byKey(const Key('create-fab')).first);
    await settle(t);
    await tapKey(t, 'create-photo');
    await pumpUntilIo(t, find.byKey(const Key('ocr-arabic-note')));
    await t.tap(find.text('لاتيني سريع'));
    await pumpUntilIo(t, find.byKey(const Key('ocr-latin-note')));
    await tapKey(t, 'ocr-camera');
    expect(latin.camera, isTrue);
    expect(arabic.camera, isNull);
    await disposeApp(t, db);
    await t.runAsync(() => root.delete(recursive: true));
  });
}
