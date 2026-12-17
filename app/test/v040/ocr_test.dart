import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:sls_app/features/ocr/photo_text_reader.dart';
import 'package:sls_assistant/sls_assistant.dart';
import 'package:sls_core/sls_core.dart';

import '../helpers.dart';
import '../smart/smart_test_utils.dart';
import '../widgets/harness.dart';
import 'v040_utils.dart';

/// A shelf tag as ML Kit would report it (Latin text only) plus its EAN-13.
const shelfTag = OcrScan(
  imageWidth: 1000,
  imageHeight: 600,
  blocks: [
    OcrTextBlock('Fresh Whole Milk', OcrRect(100, 50, 600, 80), lineHeight: 80),
    OcrTextBlock('1 L', OcrRect(100, 150, 120, 40), lineHeight: 40),
    OcrTextBlock('SAR 5.50', OcrRect(600, 150, 250, 60), lineHeight: 60),
    OcrTextBlock('6281007031233', OcrRect(150, 520, 400, 30), lineHeight: 30),
  ],
  codes: [OcrCode(milkCode, OcrCodeFormat.ean13, OcrRect(150, 300, 400, 250))],
);

class FakeReader implements PhotoTextReader {
  FakeReader(this.scan, {this.available = true});
  final OcrScan scan;
  @override
  final bool available;
  bool? camera;
  @override
  Future<String?> pick({required bool camera}) async {
    this.camera = camera;
    return '/photo.jpg';
  }

  @override
  Future<OcrScan> read(String path) async => scan;
}

void main() {
  testWidgets('photo → recognised blocks → design at the chosen size → editor', (t) async {
    final reader = FakeReader(shelfTag);
    final db = await pumpApp(
      t,
      size: const Size(412, 915),
      overrides: [photoTextReaderProvider.overrideWithValue(reader)],
    );
    await t.tap(find.byKey(const Key('create-fab')).first);
    await settle(t);
    await tapKey(t, 'create-photo');
    expect(find.byKey(const Key('ocr-latin-note')), findsOneWidget);
    expect(find.textContaining('العربي غير مدعومة'), findsOneWidget);
    await tapKey(t, 'ocr-size-58x40');
    await tapKey(t, 'ocr-gallery');
    expect(reader.camera, isFalse);
    expect(find.text('وُجد 3 نص و1 رمز'), findsOneWidget);
    expect(find.byKey(const Key('ocr-preview')), findsOneWidget);
    await t.scrollUntilVisible(
      find.byKey(const Key('ocr-open')),
      300,
      scrollable: find.byType(Scrollable).last,
    );
    await settle(t);
    expect(find.text('SAR 5.50'), findsOneWidget);
    await tapKey(t, 'ocr-open');
    expect(find.byKey(const Key('label-canvas')), findsOneWidget);
    final docs = (await t.runAsync(() => designs(db).watchRecent().first))!;
    final d = docs.firstWhere((x) => x.name == 'ملصق من صورة');
    final full = (await t.runAsync(() => designs(db).load(d.id)))!;
    expect(full.canvas.width, 5800);
    expect(full.elements.whereType<BarcodeElement>().single.data, milkCode);
    await disposeApp(t, db);
  });

  testWidgets('nothing readable says so and offers no design', (t) async {
    final db = await pumpApp(
      t,
      size: const Size(412, 915),
      overrides: [
        photoTextReaderProvider.overrideWithValue(
          FakeReader(const OcrScan(imageWidth: 10, imageHeight: 10)),
        ),
      ],
    );
    go(t, '/ocr');
    await settle(t);
    await tapKey(t, 'ocr-camera');
    expect(find.byKey(const Key('ocr-nothing')), findsOneWidget);
    expect(find.byKey(const Key('ocr-open')), findsNothing);
    await disposeApp(t, db);
  });

  testWidgets('Windows/desktop: «من صورة» is not offered', (t) async {
    final db = await pumpApp(
      t,
      overrides: [
        photoTextReaderProvider.overrideWithValue(FakeReader(shelfTag, available: false)),
      ],
    );
    await t.tap(find.byKey(const Key('create-fab')).first);
    await settle(t);
    expect(find.byKey(const Key('create-blank')), findsOneWidget);
    expect(find.byKey(const Key('create-photo')), findsNothing);
    await disposeApp(t, db);
  });
}
