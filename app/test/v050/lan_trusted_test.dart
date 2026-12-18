import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:sls_app/app/app.dart';
import 'package:sls_app/features/lan/application/lan_providers.dart';
import 'package:sls_app/features/lan/application/lan_trust_store.dart';

import '../helpers.dart';
import '../smart/smart_test_utils.dart';
import '../v040/lan_test.dart' show hostOverrides, secrets;
import '../widgets/harness.dart';

void main() {
  setUp(() => secrets.values.clear());

  testWidgets('PC: a paired phone stays trusted after a restart; «إلغاء الثقة» removes it', (
    t,
  ) async {
    final db = memoryDb();
    await pumpApp(t, db: db, overrides: hostOverrides());
    go(t, '/settings');
    await settle(t);
    await t.ensureVisible(find.byKey(const Key('lan-host-switch')));
    expect(
      find.text('لا توجد هواتف موثوقة بعد. يصبح الهاتف موثوقاً بعد إدخال الرمز السري مرة واحدة.'),
      findsOneWidget,
    );
    await tapKey(t, 'lan-host-switch');
    final c = ProviderScope.containerOf(t.element(find.byType(SlsApp)));
    final (d, secret) = c
        .read(lanHostControllerProvider.notifier)
        .host!
        .registry
        .issue('هاتف أحمد');
    await settle(t);
    expect(find.text('هاتف أحمد'), findsOneWidget);
    expect(find.text('هواتف موثوقة: 1'), findsOneWidget);
    expect(
      secrets.values[LanTrustStore.secretKey(d.id)],
      secret,
      reason: 'secret in the key store',
    );
    // Restart the app on the same database and key store, host left off.
    await tapKey(t, 'lan-host-switch');
    await t.pumpWidget(const SizedBox());
    await settle(t, 4);
    await pumpApp(t, db: db, overrides: hostOverrides());
    go(t, '/settings');
    await settle(t);
    await t.ensureVisible(find.byKey(const Key('lan-trusted')));
    expect(find.text('هاتف أحمد'), findsOneWidget, reason: 'still trusted');
    await tapKey(t, 'lan-revoke-${d.id}');
    expect(find.textContaining('سيحتاج «هاتف أحمد» إلى الرمز السري'), findsOneWidget);
    await tapKey(t, 'lan-revoke-ok');
    expect(find.text('هاتف أحمد'), findsNothing);
    expect(secrets.values, isEmpty, reason: 'the secret is deleted too');
    await disposeApp(t, db);
  });
}
