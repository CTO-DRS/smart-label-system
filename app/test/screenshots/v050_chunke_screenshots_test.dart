import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:sls_app/app/app.dart';
import 'package:sls_app/app/router.dart';
import 'package:sls_app/data/repositories/audit_repository.dart';
import 'package:sls_app/data/repositories/settings_repository.dart';
import 'package:sls_app/features/lan/application/lan_providers.dart';
import 'package:sls_app/features/queue/application/batch_queue_source.dart';
import 'package:sls_app/features/queue/application/queue_providers.dart';
import 'package:sls_app/features/sync/application/sync_service.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:sls_printing/sls_printing.dart';
import 'package:sls_team/sls_team.dart';

import '../golden/golden_support.dart';
import '../v050e/team_test.dart' show savedTeam, teamOverrides;
import '../widgets/harness.dart';
import 'screenshots_test.dart' show dir, shoot;

/// v0.5.0 chunk E renders (Arabic): users and roles, a queue job waiting
/// for approval with the PIN dialog, the sync screen. Runs only with
/// SLS_SHOTS_DIR.
void main() {
  setUpAll(loadAppFonts);
  tearDown(() => AuditActor.current = AuditActor.single);
  const phone = Size(412, 915);
  final skip = dir == null;

  Future<void> signIn(WidgetTester t, String name, String pin) async {
    await t.tap(find.byKey(Key('team-user-$name')));
    await settle(t, 2);
    await t.enterText(find.byKey(const Key('team-pin')), pin);
    await t.tap(find.byKey(const Key('team-sign-in')));
    for (var i = 0; i < 3; i++) {
      await settle(t);
    }
  }

  Future<void> go(WidgetTester t, String path) async {
    ProviderScope.containerOf(t.element(find.byType(SlsApp))).read(routerProvider).go(path);
    for (var i = 0; i < 4; i++) {
      await settle(t);
    }
  }

  testWidgets('Users and roles', (t) async {
    final team = await t.runAsync(
      () => savedTeam(policy: const ApprovalPolicy(enabled: true, maxLabels: 100)),
    );
    await shoot(
      t,
      'v050_roles',
      phone,
      overrides: teamOverrides(team!),
      before: () async {
        await signIn(t, 'سارة', '2580');
        await go(t, '/team/users');
      },
    );
  }, skip: skip);

  testWidgets('Approval', (t) async {
    final team = await t.runAsync(
      () => savedTeam(policy: const ApprovalPolicy(enabled: true, maxLabels: 2)),
    );
    await shoot(
      t,
      'v050_approval',
      phone,
      overrides: [
        ...teamOverrides(team!),
        queueStoreProvider.overrideWithValue(MemoryQueueStore()),
      ],
      before: () async {
        await signIn(t, 'ريم', '2468');
        final q = await t.runAsync(
          () => ProviderScope.containerOf(
            t.element(find.byType(SlsApp)),
          ).read(queueEngineProvider.future),
        );
        await t.runAsync(
          () => q!.enqueue(
            printerId: 'p1',
            title: 'ملصق منتج 58×40',
            totalUnits: 240,
            spec: const BatchQueueSpec(designId: 'd1').toJson(),
            needsApproval: true,
            requestedBy: 'ريم',
          ),
        );
        await go(t, '/printers/queue');
        await t.tap(find.byKey(const Key('queue-approve')));
        await settle(t);
        await t.enterText(find.byKey(const Key('approval-pin')), '1357');
        await settle(t, 2);
      },
    );
  }, skip: skip);

  testWidgets('Sync', (t) async {
    await shoot(
      t,
      'v050_sync',
      phone,
      path: '/settings/sync',
      overrides: [lanClientSupportedProvider.overrideWithValue(true)],
      seedMore: (db) => SettingsRepository(db).write(SyncService.folderKey, r'E:\SmartLabel-Sync'),
    );
  }, skip: skip);
}
