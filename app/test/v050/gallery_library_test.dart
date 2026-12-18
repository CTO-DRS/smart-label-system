import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:sls_app/data/repositories/audit_repository.dart';
import 'package:sls_app/data/repositories/design_repository.dart';
import 'package:sls_app/features/expiry/expiry_providers.dart';
import 'package:sls_app/features/library/application/template_print.dart';
import 'package:sls_app/features/smart/presentation/wizard_page.dart';
import 'package:sls_assistant/sls_assistant.dart';
import 'package:sls_core/sls_core.dart';
import 'package:sls_import/sls_import.dart';

import '../helpers.dart';
import '../smart/smart_test_utils.dart';
import '../v040/v040_utils.dart';
import '../widgets/harness.dart';
import 'expiry_test.dart' show FakeAlerts, repoOf;

final day = DateTime(2026, 12, 18, 9);

void main() {
  test('product record for a template: gallery names, batch and GS1 string', () {
    const p = ProductRecord(id: 'p', name: 'حليب', barcode: milkCode, priceMinor: 550);
    final b = ExpiryBatch(
      id: 'b',
      productId: 'p',
      productName: 'حليب',
      expiry: DateTime(2027, 1, 31),
      batch: 'L7',
    );
    final r = productLabelRecord(p, batch: b, today: day);
    expect(r['name_ar'], 'حليب');
    expect(r['price'], '5.50');
    expect(r['expiry'], '2027-01-31');
    expect(r['batch'], 'L7');
    expect(r['gs1'], '(01)06281007031233(17)270131(10)L7');
    // A batch outside GS1's character set: no GS1 string, no crash.
    final odd = ExpiryBatch(id: 'b', productId: 'p', productName: 'x', expiry: day, batch: 'دفعة');
    expect(productLabelRecord(p, batch: odd, today: day).containsKey('gs1'), isFalse);
  });

  testWidgets('gallery: search folds Arabic, size filter, empty state, wizard button', (t) async {
    final db = await pumpApp(t);
    go(t, '/templates');
    await settle(t);
    await t.tap(find.byKey(const Key('open-gallery')));
    await settle(t);
    expect(find.text('معرض القوالب'), findsOneWidget);
    await t.enterText(find.byKey(const Key('gallery-search')), 'ميزان');
    await settle(t);
    expect(find.byKey(const ValueKey('tpl-g_scale_58x40')), findsOneWidget);
    expect(find.byKey(const ValueKey('tpl-g_price_40x30')), findsNothing);
    await t.tap(find.byKey(const Key('gallery-size')));
    await settle(t);
    await t.tap(find.text('\u206660×60\u2069 مم').last);
    await settle(t);
    expect(find.byKey(const ValueKey('tpl-g_scale_58x40')), findsNothing);
    expect(find.byKey(const ValueKey('tpl-g_scale_60x60')), findsOneWidget);
    expect(find.text('1 قالب'), findsOneWidget);
    // Hamza and ta marbuta folded: «صلاحيه» finds «صلاحية».
    await t.tap(find.byKey(const Key('gallery-size')));
    await settle(t);
    await t.tap(find.text('كل المقاسات').last);
    await t.enterText(find.byKey(const Key('gallery-search')), 'صلاحيه');
    await settle(t);
    expect(find.byKey(const ValueKey('tpl-g_food_58x40')), findsOneWidget);
    await t.enterText(find.byKey(const Key('gallery-search')), 'zzzz');
    await settle(t);
    expect(find.text('لا توجد قوالب تطابق البحث'), findsOneWidget);
    await t.tap(find.byKey(const Key('gallery-wizard')));
    await settle(t);
    expect(find.byType(WizardPage), findsOneWidget);
    await disposeApp(t, db);
  });

  testWidgets('product form picks a gallery template (picker mode) and saves it', (t) async {
    final db = memoryDb();
    final id = await seedProduct(t, db);
    await pumpApp(t, db: db);
    go(t, '/library');
    await settle(t);
    await t.tap(find.byKey(Key('product-$id')));
    await settle(t);
    expect(find.textContaining('القالب عند الطباعة: بدون'), findsOneWidget);
    await t.tap(find.byKey(const Key('product-template')));
    await settle(t);
    expect(find.text('اختر قالباً'), findsOneWidget);
    expect(find.byKey(const Key('gallery-wizard')), findsNothing);
    await t.enterText(find.byKey(const Key('gallery-search')), 'مخبوزات');
    await settle(t);
    await t.tap(find.byKey(const ValueKey('tpl-g_bakery_40x30')));
    await settle(t);
    expect(find.textContaining('مخبوزات وحلويات'), findsOneWidget);
    await t.tap(find.byKey(const Key('product-save')));
    await settle(t, 20);
    final p = (await allProducts(t, db)).single;
    expect(p.defaultTemplateId, 'g_bakery_40x30');
    await disposeApp(t, db);
  });

  testWidgets('«اطبع بالقالب» prefills the default template and opens /print/:id', (t) async {
    final db = memoryDb();
    final id = await seedProduct(t, db);
    await t.runAsync(() async {
      await products(db).setDefaultTemplate(id, 'g_gs1_dm_40x30');
      await repoOf(db).add(productId: id, expiry: DateTime(2027, 3, 31), batchNo: 'B9');
    });
    await pumpApp(
      t,
      db: db,
      overrides: [
        expiryAlertsProvider.overrideWithValue(FakeAlerts(supported: false)),
        expiryClockProvider.overrideWithValue(() => day),
      ],
    );
    go(t, '/library');
    await settle(t);
    await t.tap(find.byKey(Key('product-menu-$id')));
    await settle(t);
    await t.tap(find.text('اطبع بالقالب'));
    await settle(t, 24);
    final designs = DesignRepository(db, AuditRepository(db));
    final list = (await t.runAsync(() => designs.watchRecent(limit: 5).first))!;
    expect(list, hasLength(1));
    final doc = (await t.runAsync(() => designs.load(list.single.id)))!;
    final dm = doc.elements.whereType<QrElement>().single;
    expect(dm.symbology, MatrixSymbology.gs1DataMatrix);
    expect(dm.data, '(01)06281007031233(17)270331(10)B9');
    expect(dm.binding?.field, 'gs1', reason: 'bindings stay for batch printing');
    final texts = doc.elements.whereType<TextElement>().map((e) => e.text).toList();
    expect(texts, contains('حليب طازج'));
    expect(texts.any((s) => s.contains('2027-03-31')), isTrue);
    await disposeApp(t, db);
  });
}
