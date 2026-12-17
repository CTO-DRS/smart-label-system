import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:sls_app/app/router.dart';
import 'package:sls_app/data/db/database.dart';
import 'package:sls_app/features/scan/barcode_scanner.dart';

import '../helpers.dart';
import '../smart/smart_test_utils.dart';
import '../widgets/harness.dart';
import 'v040_utils.dart';

Future<AppDatabase> openLibrary(
  WidgetTester t, {
  FakeScanner? scanner,
  Future<void> Function(AppDatabase db)? seed,
}) async {
  final db = memoryDb();
  await seed?.call(db);
  await pumpApp(
    t,
    db: db,
    overrides: [barcodeScannerProvider.overrideWithValue(scanner ?? FakeScanner(null))],
  );
  go(t, Routes.library);
  await settle(t);
  return db;
}

Future<void> fillForm(WidgetTester t, Map<String, String> v) async {
  for (final e in v.entries) {
    await t.enterText(find.byKey(Key('product-${e.key}')), e.value);
  }
  await t.pump();
}

void main() {
  testWidgets('add, edit and find products in «مكتبة المنتجات»', (t) async {
    final db = await openLibrary(t);
    expect(find.text('مكتبة المنتجات'), findsWidgets);
    expect(find.textContaining('لا توجد منتجات بعد'), findsOneWidget);

    await t.tap(find.byKey(const Key('library-add')));
    await settle(t);
    await fillForm(t, {'name': 'حليب طازج', 'barcode': milkCode, 'price': '5.50'});
    await t.tap(find.byKey(const Key('product-save')));
    await settle(t);
    await t.tap(find.byKey(const Key('library-add')));
    await settle(t);
    await fillForm(t, {'name': 'خبز بر', 'price': '2', 'sku': 'B-2'});
    await t.tap(find.byKey(const Key('product-save')));
    await settle(t);

    var all = await allProducts(t, db);
    expect(all.map((p) => p.name), containsAll(['حليب طازج', 'خبز بر']));
    final milk = all.firstWhere((p) => p.name == 'حليب طازج');
    expect(milk.barcode, milkCode);
    expect(milk.priceMinor, 550);
    expect(find.text('حليب طازج'), findsOneWidget);

    // Search by bar code, by name, and by SKU.
    await t.enterText(find.byKey(const Key('library-search')), '62810070');
    await settle(t);
    expect(find.text('حليب طازج'), findsOneWidget);
    expect(find.text('خبز بر'), findsNothing);
    await t.enterText(find.byKey(const Key('library-search')), 'خبز');
    await settle(t);
    expect(find.text('خبز بر'), findsOneWidget);
    expect(find.text('حليب طازج'), findsNothing);
    await t.enterText(find.byKey(const Key('library-search')), 'B-2');
    await settle(t);
    expect(find.text('خبز بر'), findsOneWidget);
    await t.enterText(find.byKey(const Key('library-search')), '');
    await settle(t);

    // Edit: tap the row, change the price.
    await t.tap(find.byKey(Key('product-${milk.id}')));
    await settle(t);
    expect(find.text('عدّل المنتج'), findsOneWidget);
    await fillForm(t, {'price': '6.25'});
    await t.tap(find.byKey(const Key('product-save')));
    await settle(t);
    all = await allProducts(t, db);
    expect(all.firstWhere((p) => p.id == milk.id).priceMinor, 625);
    expect(all, hasLength(2));
    await disposeApp(t, db);
  });

  testWidgets('invalid input is explained inline; duplicate bar codes are refused', (t) async {
    final db = await openLibrary(t, seed: (db) => seedProduct(t, db));
    await t.tap(find.byKey(const Key('library-add')));
    await settle(t);
    await t.tap(find.byKey(const Key('product-save')));
    await settle(t);
    expect(await allProducts(t, db), hasLength(1), reason: 'empty name is not saved');
    await fillForm(t, {'name': 'حليب آخر', 'barcode': milkCode, 'price': '3'});
    await t.tap(find.byKey(const Key('product-save')));
    await settle(t);
    expect(find.textContaining('حليب طازج'), findsWidgets, reason: 'names the product that has it');
    expect(await allProducts(t, db), hasLength(1));
    await disposeApp(t, db);
  });

  testWidgets('select and delete products, then «تراجع» restores them', (t) async {
    late String a, b;
    final db = await openLibrary(
      t,
      seed: (db) async {
        a = await seedProduct(t, db);
        b = await seedProduct(t, db, name: 'تمر سكري', barcode: null, sku: 'D-3');
      },
    );
    await t.tap(find.byKey(Key('select-$a')));
    await t.tap(find.byKey(Key('select-$b')));
    await settle(t);
    expect(find.byKey(const Key('library-batch')), findsOneWidget);
    await t.tap(find.byKey(const Key('library-delete')));
    await settle(t);
    expect(await allProducts(t, db), isEmpty);
    expect(find.byType(SnackBar), findsOneWidget);
    await t.tap(find.text('تراجع'));
    await settle(t);
    expect((await allProducts(t, db)).map((p) => p.id), unorderedEquals([a, b]));
    await disposeApp(t, db);
  });
}
