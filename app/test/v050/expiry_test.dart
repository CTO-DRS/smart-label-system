import 'package:flutter/material.dart';
import 'package:flutter_local_notifications_windows/flutter_local_notifications_windows.dart'
    as win;
import 'package:flutter_test/flutter_test.dart';
import 'package:sls_import/sls_import.dart';
import 'package:sls_app/data/db/database.dart';
import 'package:sls_app/data/repositories/audit_repository.dart';
import 'package:sls_app/data/repositories/settings_repository.dart';
import 'package:sls_app/features/expiry/batch_dialog.dart';
import 'package:sls_app/features/expiry/expiry_alerts.dart';
import 'package:sls_app/features/expiry/expiry_providers.dart';
import 'package:sls_app/features/expiry/expiry_repository.dart';
import 'package:sls_app/shared/l10n/gen/app_localizations.dart';

import '../helpers.dart';
import '../smart/smart_test_utils.dart';
import '../v040/v040_utils.dart';
import '../widgets/harness.dart';

class FakeAlerts implements ExpiryAlerts {
  FakeAlerts({this.supported = true, this.allowed = true});
  @override
  final bool supported;
  bool allowed;
  final shown = <ExpiryAlert>[];
  @override
  Future<bool> ensurePermission() async => allowed;
  @override
  Future<void> show(List<ExpiryAlert> alerts) async => shown.addAll(alerts);
}

ExpiryRepository repoOf(AppDatabase db) =>
    ExpiryRepository(db, AuditRepository(db), SettingsRepository(db));

final today = DateTime(2026, 12, 18, 9);
final ar = lookupAppLocalizations(const Locale('ar'));

/// Milk: one batch expired 2 days ago, one in 3 days, one in 60 days.
Future<String> seedBatches(WidgetTester? t, AppDatabase db) async {
  Future<String> body() async {
    final p = await products(
      db,
    ).save(const ProductRecord(name: 'حليب طازج', barcode: milkCode, priceMinor: 550, sku: 'M-1'));
    final r = repoOf(db);
    await r.add(productId: p, expiry: DateTime(2026, 12, 16), batchNo: 'L-OLD');
    await r.add(productId: p, expiry: DateTime(2026, 12, 21), batchNo: 'L2412', quantity: 40);
    await r.add(productId: p, expiry: DateTime(2027, 2, 16));
    return p;
  }

  return t == null ? body() : (await t.runAsync(body))!;
}

void main() {
  test('the Windows notifications plugin compiles with the xml 7 override', () {
    expect(win.FlutterLocalNotificationsWindows, isNotNull);
  });

  test('parseExpiryDate takes yyyy-mm-dd with Arabic-Indic digits, rejects bad days', () {
    expect(parseExpiryDate('2027-03-31'), DateTime(2027, 3, 31));
    expect(parseExpiryDate('٢٠٢٧-٠٣-٠٥'), DateTime(2027, 3, 5));
    expect(parseExpiryDate('2027-02-30'), isNull);
    expect(parseExpiryDate('31/03/2027'), isNull);
  });

  test('check notifies each batch once per state, then nothing new', () async {
    final db = memoryDb();
    await seedBatches(null, db);
    final alerts = FakeAlerts();
    final r1 = await runExpiryCheck(repo: repoOf(db), alerts: alerts, now: today, l: ar);
    expect(r1, (due: 2, notified: 2, permissionDenied: false));
    expect(alerts.shown.map((a) => a.title), [
      'انتهت صلاحية: حليب طازج',
      'قارب على الانتهاء: حليب طازج',
    ]);
    expect(alerts.shown.first.body, contains('L-OLD'));
    expect(alerts.shown.last.body, contains('بعد 3 أيام'));
    final r2 = await runExpiryCheck(repo: repoOf(db), alerts: alerts, now: today, l: ar);
    expect(r2.notified, 0);
    expect(r2.due, 0);
    // A longer lead time brings the third batch in.
    await repoOf(db).setLeadDays(60);
    final r3 = await runExpiryCheck(repo: repoOf(db), alerts: alerts, now: today, l: ar);
    expect(r3.notified, 1);
    await db.close();
  });

  test('permission refused or no system notifications: nothing is marked shown', () async {
    final db = memoryDb();
    await seedBatches(null, db);
    final denied = FakeAlerts(allowed: false);
    final r = await runExpiryCheck(repo: repoOf(db), alerts: denied, now: today, l: ar);
    expect(r, (due: 2, notified: 0, permissionDenied: true));
    final inApp = await runExpiryCheck(
      repo: repoOf(db),
      alerts: const InAppExpiryAlerts(),
      now: today,
      l: ar,
    );
    expect(inApp, (due: 2, notified: 0, permissionDenied: false));
    expect(await repoOf(db).sentKeys(), isEmpty);
    await db.close();
  });

  testWidgets('expiry page lists expired and soon, changes lead time, «افحص الآن»', (t) async {
    final db = memoryDb();
    await seedBatches(t, db);
    final alerts = FakeAlerts(supported: false);
    await pumpApp(
      t,
      db: db,
      overrides: [
        expiryAlertsProvider.overrideWithValue(alerts),
        expiryClockProvider.overrideWithValue(() => today),
      ],
    );
    go(t, '/library/expiry');
    await settle(t);
    expect(find.text('تواريخ الانتهاء'), findsOneWidget);
    expect(find.text('منتهية (1)'), findsOneWidget);
    expect(find.text('تنتهي قريباً (1)'), findsOneWidget);
    expect(find.text('منذ يومين'), findsOneWidget);
    expect(find.text('بعد 3 أيام'), findsOneWidget);
    expect(find.textContaining('لا إشعارات نظام'), findsOneWidget);
    expect(find.textContaining('1 دفعة أخرى'), findsOneWidget);

    await t.tap(find.byKey(const Key('expiry-check')));
    await settle(t);
    expect(find.text('2 تنبيه في القائمة'), findsOneWidget);

    await t.tap(find.byKey(const Key('expiry-lead')));
    await settle(t);
    await t.tap(find.text('30 يوماً').last);
    await settle(t);
    expect(await t.runAsync(() => repoOf(db).leadDays()), 30);
    expect(find.text('تنتهي قريباً (1)'), findsOneWidget);
    await disposeApp(t, db);
  });

  testWidgets('add a batch from the dialog with a typed date', (t) async {
    final db = memoryDb();
    await seedProduct(t, db);
    await pumpApp(
      t,
      db: db,
      overrides: [
        expiryAlertsProvider.overrideWithValue(FakeAlerts(supported: false)),
        expiryClockProvider.overrideWithValue(() => today),
      ],
    );
    go(t, '/library/expiry');
    await settle(t);
    expect(find.text('لا توجد دفعات منتهية أو قريبة الانتهاء'), findsOneWidget);
    await t.tap(find.byKey(const Key('expiry-add')));
    await settle(t);
    await t.tap(find.byKey(const Key('batch-save')));
    await settle(t);
    expect(find.text('اختر المنتج أولاً'), findsOneWidget);
    await t.tap(find.byKey(const Key('batch-product')));
    await settle(t);
    await t.tap(find.text('حليب طازج').last);
    await settle(t);
    await t.enterText(find.byKey(const Key('batch-date')), '2026-12-20');
    await t.enterText(find.byKey(const Key('batch-no')), 'B7');
    await t.tap(find.byKey(const Key('batch-save')));
    await settle(t, 20);
    expect(find.text('تنتهي قريباً (1)'), findsOneWidget);
    expect(find.textContaining('B7'), findsOneWidget);
    await disposeApp(t, db);
  });
}
