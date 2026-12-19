import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:sls_app/data/db/database.dart';
import 'package:sls_app/data/repositories/audit_repository.dart';
import 'package:sls_app/features/expiry/expiry_providers.dart';
import 'package:sls_app/features/library/application/product_repository.dart';
import 'package:sls_import/sls_import.dart';

import '../golden/golden_support.dart';
import '../v050/expiry_test.dart' show FakeAlerts, repoOf;
import '../widgets/harness.dart';
import 'screenshots_test.dart' show dir, shoot;

/// v0.5.0 chunk D renders (Arabic): template gallery, GS1 builder, scale
/// label, expiry dates. Runs only with SLS_SHOTS_DIR.
void main() {
  setUpAll(loadAppFonts);
  const phone = Size(412, 915), desk = Size(1440, 900);
  final skip = dir == null;
  final today = DateTime(2026, 12, 18, 9);
  final clock = expiryClockProvider.overrideWithValue(() => today);

  Future<void> type(WidgetTester t, String key, String text) async {
    await t.enterText(find.byKey(Key(key)), text);
    await settle(t, 4);
  }

  testWidgets(
    'Template gallery',
    (t) => shoot(t, 'v050_gallery', desk, path: '/templates/gallery'),
    skip: skip,
  );

  testWidgets(
    'GS1 builder',
    (t) => shoot(
      t,
      'v050_gs1',
      phone,
      path: '/library/gs1',
      overrides: [clock],
      before: () async {
        await type(t, 'gs1-gtin', '6281007031233');
        await type(t, 'gs1-expiry', '2027-12-31');
        await type(t, 'gs1-batch', 'L2401');
        await type(t, 'gs1-serial', 'S1001');
        await t.tap(find.text('GS1 DataMatrix'));
        await settle(t, 4);
        FocusManager.instance.primaryFocus?.unfocus();
        await settle(t, 4);
        // Scroll to the end: «أنشئ ملصقاً» must sit clear of the bar's + button.
        await t.drag(find.byType(ListView).first, const Offset(0, -600));
        await settle(t, 4);
      },
    ),
    skip: skip,
  );

  testWidgets(
    'Scale label',
    (t) => shoot(
      t,
      'v050_scale',
      phone,
      path: '/library/scale',
      before: () async {
        await type(t, 'scale-prefix', '21');
        await type(t, 'scale-item', '5');
        await type(t, 'scale-value', '5');
        await type(t, 'scale-dec', '3');
        await type(t, 'scale-code', '12345');
        await type(t, 'scale-amount', '1.25');
        await type(t, 'scale-unit', '39.99');
        FocusManager.instance.primaryFocus?.unfocus();
        await settle(t, 4);
      },
    ),
    skip: skip,
  );

  testWidgets('Expiry dates', (t) async {
    debugDisableShadows = false; // real FAB shadow instead of the test outline
    try {
      await shoot(
        t,
        'v050_expiry',
        phone,
        path: '/library/expiry',
        overrides: [clock, expiryAlertsProvider.overrideWithValue(FakeAlerts())],
        seedMore: (AppDatabase db) async {
          final products = ProductRepository(db, AuditRepository(db));
          final r = repoOf(db);
          final milk = await products.save(
            const ProductRecord(name: 'حليب طازج كامل الدسم', barcode: '6281007031233'),
          );
          final bread = await products.save(const ProductRecord(name: 'خبز بر'));
          final dates = await products.save(const ProductRecord(name: 'تمر سكري فاخر'));
          await r.add(productId: milk, expiry: DateTime(2026, 12, 16), batchNo: 'L2398');
          await r.add(productId: bread, expiry: DateTime(2026, 12, 18), quantity: 24);
          await r.add(
            productId: milk,
            expiry: DateTime(2026, 12, 21),
            batchNo: 'L2412',
            quantity: 40,
          );
          await r.add(productId: dates, expiry: DateTime(2026, 12, 24), batchNo: 'D-77');
          await r.add(productId: dates, expiry: DateTime(2027, 6, 1), batchNo: 'D-90');
        },
      );
    } finally {
      debugDisableShadows = true;
    }
  }, skip: skip);
}
