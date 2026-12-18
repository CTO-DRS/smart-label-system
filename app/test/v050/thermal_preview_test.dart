import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:sls_app/data/db/database.dart';
import 'package:sls_core/sls_core.dart';

import '../printing/fakes.dart';
import '../smart/smart_test_utils.dart';
import '../widgets/harness.dart';

/// A 50 × 25 mm design with a Latin name (native), a bar code (native), an
/// Arabic line (bitmap) and a box that runs past the 50 mm stock and the
/// 104 mm head is not reached: the stock edge cuts it.
LabelDocument thermalDoc({bool clipped = false}) => arabicDoc(
  extra: [
    TextElement(
      const ElementCommon(
        id: 'n',
        name: 'Name',
        frame: Frame(x: 200, y: 1100, width: 2000, height: 300),
      ),
      text: 'MILK 1L',
    ),
    BarcodeElement(
      const ElementCommon(id: 'b', frame: Frame(x: 2600, y: 1100, width: 2200, height: 1200)),
      symbology: BarcodeSymbology.ean13,
      data: '590123412345',
    ),
    if (clipped)
      RectElement(
        const ElementCommon(
          id: 'edge',
          name: 'إطار',
          frame: Frame(x: 3500, y: 150, width: 2000, height: 700),
        ),
      ),
  ],
);

Future<AppDatabase> openThermal(WidgetTester t, {bool clipped = false}) async {
  final db = await pumpApp(t, size: const Size(412, 915));
  await seedPrinter(t, db, tcpPrinter());
  await seedDoc(t, db, thermalDoc(clipped: clipped));
  go(t, '/editor/d1');
  for (var i = 0; i < 3; i++) {
    await settle(t);
  }
  await t.tap(find.byKey(const Key('editor-menu')));
  await settle(t);
  await t.tap(find.byKey(const Key('menu-thermal')));
  for (var i = 0; i < 6; i++) {
    await settle(t);
  }
  return db;
}

void main() {
  testWidgets('editor menu opens the print dialog on «معاينة حرارية»', (t) async {
    final db = await openThermal(t);
    expect(find.byKey(const Key('thermal-preview')), findsOneWidget);
    expect(find.byKey(const Key('print-bitmap')), findsNothing);
    expect(find.text('صورة نقطية'), findsOneWidget);
    expect(find.text('أمر الطابعة'), findsOneWidget);
    expect(find.byKey(const Key('thermal-no-clip')), findsOneWidget);
    expect(find.textContaining('400 × 200'), findsOneWidget, reason: '50 × 25 mm at 203 dpi');
    await t.tap(find.byKey(const Key('thermal-toggle')));
    await settle(t);
    expect(find.byKey(const Key('print-bitmap')), findsOneWidget);
    expect(find.byKey(const Key('thermal-preview')), findsNothing);
    await disposeApp(t, db);
  });

  testWidgets('a part past the label stock is reported with its element name', (t) async {
    final db = await openThermal(t, clipped: true);
    final clip = find.byKey(const Key('thermal-clip-edge-right'));
    await t.ensureVisible(clip);
    expect(clip, findsOneWidget);
    expect(find.textContaining('«\u2068إطار\u2069» يُقصّ منه'), findsOneWidget);
    expect(find.textContaining('الحافة اليمنى'), findsOneWidget);
    await disposeApp(t, db);
  });
}
