import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:sls_app/data/db/database.dart';
import 'package:sls_app/features/scan/barcode_scanner.dart';
import 'package:sls_app/features/scan/scan_page.dart';
import 'package:sls_app/shared/l10n/gen/app_localizations.dart';
import 'package:sls_core/sls_core.dart';

import '../helpers.dart';
import '../smart/smart_test_utils.dart';
import '../widgets/harness.dart';
import 'library_test.dart' show openLibrary;
import 'v040_utils.dart';

/// Opens /editor/d1 on a [productDoc] with one library product seeded.
Future<AppDatabase> openProductEditor(
  WidgetTester t,
  FakeScanner scanner, {
  LabelDocument? doc,
  Future<void> Function(AppDatabase db)? seed,
}) async {
  final db = memoryDb();
  await seedDesign(t, db, doc ?? productDoc());
  await seedProduct(t, db);
  await seed?.call(db);
  await pumpApp(t, db: db, overrides: [barcodeScannerProvider.overrideWithValue(scanner)]);
  go(t, '/editor/d1');
  await settle(t);
  expect(find.byKey(const Key('label-canvas')), findsOneWidget);
  return db;
}

void main() {
  testWidgets('editor «امسح الباركود» fills the design from the library product', (t) async {
    final scanner = FakeScanner(milkCode);
    final db = await openProductEditor(t, scanner);
    await t.tap(find.byKey(const ValueKey('layer-code')));
    await settle(t);
    await tapKey(t, 'scan-code');
    expect(scanner.calls, 1);
    expect(find.textContaining('وُجد في المكتبة: حليب طازج'), findsOneWidget);
    await waitAutosave(t);
    final d = (await loadDoc(t, db))!;
    expect(textOf(d, 'name'), 'حليب طازج');
    expect(textOf(d, 'price'), '5.50 SAR');
    expect((d.elements.firstWhere((e) => e.id == 'code') as BarcodeElement).data, milkCode);
    await disposeApp(t, db);
  });

  testWidgets('editor scan of an unknown valid code only sets the bar code', (t) async {
    final scanner = FakeScanner('4006381333931');
    final db = await openProductEditor(t, scanner);
    await t.tap(find.byKey(const ValueKey('layer-code')));
    await settle(t);
    await tapKey(t, 'scan-code');
    await waitAutosave(t);
    final d = (await loadDoc(t, db))!;
    expect((d.elements.firstWhere((e) => e.id == 'code') as BarcodeElement).data, '4006381333931');
    expect(textOf(d, 'name'), isEmpty);
    await disposeApp(t, db);
  });

  testWidgets('no camera (Windows): the scan buttons are hidden', (t) async {
    final db = await openProductEditor(t, FakeScanner(milkCode, available: false));
    await t.tap(find.byKey(const ValueKey('layer-code')));
    await settle(t);
    expect(find.byKey(const Key('scan-code')), findsNothing);
    await disposeApp(t, db);
  });

  testWidgets('library scan: a known code goes into the search', (t) async {
    final db = await openLibrary(
      t,
      scanner: FakeScanner(milkCode),
      seed: (db) async {
        await seedProduct(t, db);
        await seedProduct(t, db, name: 'خبز بر', barcode: null, sku: 'B-2');
      },
    );
    await t.tap(find.byKey(const Key('library-scan')));
    await settle(t);
    final field = t.widget<TextField>(find.byKey(const Key('library-search')));
    expect(field.controller!.text, milkCode);
    expect(find.text('خبز بر'), findsNothing);
    expect(find.textContaining('وُجد في المكتبة'), findsOneWidget);
    await disposeApp(t, db);
  });

  testWidgets('library scan: an unknown code opens «أضف منتجاً» with the code', (t) async {
    final db = await openLibrary(t, scanner: FakeScanner('4006381333931'));
    await t.tap(find.byKey(const Key('library-scan')));
    await settle(t);
    final code = t.widget<TextFormField>(find.byKey(const Key('product-barcode')));
    expect(code.controller!.text, '4006381333931');
    await t.enterText(find.byKey(const Key('product-name')), 'قلم');
    await t.enterText(find.byKey(const Key('product-price')), '3');
    await t.tap(find.byKey(const Key('product-save')));
    await settle(t);
    expect((await allProducts(t, db)).single.barcode, '4006381333931');
    await disposeApp(t, db);
  });

  testWidgets('scanner screen without a camera: typed code is returned', (t) async {
    String? got = 'unset';
    await t.pumpWidget(
      MaterialApp(
        locale: const Locale('ar'),
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        supportedLocales: AppLocalizations.supportedLocales,
        home: Builder(
          builder: (c) => TextButton(
            key: const Key('open'),
            onPressed: () async => got = await Navigator.of(c).push<String>(
              MaterialPageRoute(
                builder: (_) => const ScanPage(preview: ColoredBox(color: Colors.black)),
              ),
            ),
            child: const Text('open'),
          ),
        ),
      ),
    );
    await t.tap(find.byKey(const Key('open')));
    await t.pumpAndSettle();
    expect(find.text('وجّه الكاميرا نحو الباركود'), findsWidgets);
    await t.tap(find.byKey(const Key('scan-manual')));
    await t.pumpAndSettle();
    await t.enterText(find.byKey(const Key('manual-code')), milkCode);
    await t.testTextInput.receiveAction(TextInputAction.done);
    await t.pumpAndSettle();
    expect(got, milkCode);
  });
}
