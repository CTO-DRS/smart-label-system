import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:sls_app/data/repositories/audit_repository.dart';
import 'package:sls_app/data/repositories/design_repository.dart';
import 'package:sls_app/features/ocr/ocr_engine.dart';
import 'package:sls_app/features/ocr/photo_text_reader.dart';
import 'package:sls_assistant/sls_assistant.dart';

import '../golden/golden_support.dart';
import '../smart/smart_test_utils.dart' show tapKey;
import '../v040/ocr_test.dart' show FakeReader, shelfTag;
import '../v050/ocr_arabic_test.dart' show FakeHttp, arabicTag, testPack;
import '../v050/size_suggest_test.dart' show bigDoc;
import '../v050/thermal_preview_test.dart' show thermalDoc;
import '../widgets/harness.dart';
import 'screenshots_test.dart' show dir, shoot;

/// v0.5.0 chunk B renders (Android phone, Arabic): Arabic OCR, thermal
/// preview, label-size suggestion. Runs only with SLS_SHOTS_DIR.
void main() {
  setUpAll(loadAppFonts);
  const phone = Size(412, 915);
  final skip = dir == null;

  testWidgets('Arabic OCR (Tesseract pack installed)', (t) async {
    final root = (await t.runAsync(() => Directory.systemTemp.createTemp('shot-ocr')))!;
    final pack = testPack();
    final manager = OcrPackManager(
      root: root,
      http: FakeHttp({
        for (final f in pack.files) f.url: f.name.substring(0, 3).toUpperCase().codeUnits,
      }),
      pack: pack,
    );
    await t.runAsync(() => manager.install());
    await shoot(
      t,
      'v050_ocr_ar',
      const Size(412, 1700),
      path: '/ocr',
      overrides: [
        photoTextReaderProvider.overrideWithValue(FakeReader(shelfTag)),
        tesseractSupportedProvider.overrideWithValue(true),
        ocrPackManagerProvider.overrideWith((ref) async => manager),
        tesseractReaderProvider.overrideWith((ref) async => FakeReader(arabicTag)),
      ],
      before: () async {
        for (
          var i = 0;
          i < 100 && find.byKey(const Key('ocr-arabic-note')).evaluate().isEmpty;
          i++
        ) {
          await t.runAsync(() => Future<void>.delayed(const Duration(milliseconds: 2)));
          await t.pump();
        }
        await tapKey(t, 'ocr-gallery');
        await t.drag(find.byType(Scrollable).last, const Offset(0, 2000));
        await settle(t);
      },
    );
    await t.runAsync(() => root.delete(recursive: true));
  }, skip: skip);

  testWidgets(
    'Thermal preview',
    (t) => shoot(
      t,
      'v050_thermal_preview',
      phone,
      path: '/print/th1?view=thermal',
      seedMore: (db) => DesignRepository(
        db,
        AuditRepository(db),
      ).create(thermalDoc(clipped: true).copyWith(id: 'th1')),
      before: () async {
        await t.ensureVisible(find.byKey(const Key('thermal-toggle')));
        await settle(t);
      },
    ),
    skip: skip,
  );

  testWidgets(
    'Label size suggestion',
    (t) => shoot(
      t,
      'v050_size_suggest',
      phone,
      path: '/editor/sz1',
      seedMore: (db) =>
          DesignRepository(db, AuditRepository(db)).create(bigDoc().copyWith(id: 'sz1')),
      before: () async {
        final coach = find.byKey(const Key('coach-close'));
        if (coach.evaluate().isNotEmpty) await tapKey(t, 'coach-close');
        await t.tap(find.byKey(const Key('editor-menu')));
        await settle(t);
        await t.tap(find.byKey(const Key('menu-size')));
        await settle(t);
      },
    ),
    skip: skip,
  );
}
