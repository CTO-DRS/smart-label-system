import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import '../widgets/harness.dart';
import 'scan_test.dart' show openProductEditor;
import 'v040_utils.dart';

Future<void> openFill(WidgetTester t) async {
  await t.tap(find.byKey(const Key('editor-menu')));
  await settle(t);
  await t.tap(find.text('املأ من منتج').last);
  await settle(t);
  expect(find.byKey(const Key('product-picker')), findsOneWidget);
}

void main() {
  testWidgets('«املأ من منتج»: search the picker and fill the design', (t) async {
    final db = await openProductEditor(
      t,
      FakeScanner(null),
      seed: (db) => seedProduct(t, db, name: 'تمر سكري', barcode: null, priceMinor: 1875),
    );
    await openFill(t);
    expect(find.text('حليب طازج'), findsOneWidget);
    expect(find.text('تمر سكري'), findsOneWidget);
    await t.enterText(find.byKey(const Key('picker-search')), 'تمر');
    await settle(t);
    expect(find.text('حليب طازج'), findsNothing);
    await t.tap(find.text('تمر سكري'));
    await settle(t);
    expect(find.byKey(const Key('product-picker')), findsNothing);
    expect(find.textContaining('تمر سكري'), findsWidgets);
    await waitAutosave(t);
    final d = (await loadDoc(t, db))!;
    expect(textOf(d, 'name'), 'تمر سكري');
    expect(textOf(d, 'price'), '18.75 SAR');
    await disposeApp(t, db);
  });

  testWidgets('picker scan returns the library product at once', (t) async {
    final scanner = FakeScanner(milkCode);
    final db = await openProductEditor(
      t,
      scanner,
      seed: (db) => seedProduct(t, db, name: 'تمر سكري', barcode: null),
    );
    await openFill(t);
    await t.tap(find.byKey(const Key('picker-scan')));
    await settle(t);
    expect(scanner.calls, 1);
    expect(find.byKey(const Key('product-picker')), findsNothing);
    await waitAutosave(t);
    expect(textOf((await loadDoc(t, db))!, 'name'), 'حليب طازج');
    await disposeApp(t, db);
  });

  testWidgets('picker shows the empty library message', (t) async {
    final db = await openProductEditor(t, FakeScanner(null));
    await openFill(t);
    await t.enterText(find.byKey(const Key('picker-search')), 'غير موجود');
    await settle(t);
    expect(find.textContaining('لا توجد منتجات بعد'), findsOneWidget);
    await disposeApp(t, db);
  });
}
