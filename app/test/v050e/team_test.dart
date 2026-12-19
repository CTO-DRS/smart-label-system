import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_riverpod/misc.dart' show Override;
import 'package:flutter_test/flutter_test.dart';
import 'package:sls_app/app/providers.dart';
import 'package:sls_app/data/repositories/audit_repository.dart';
import 'package:sls_app/data/repositories/settings_repository.dart';
import 'package:sls_app/features/team/application/route_guard.dart';
import 'package:sls_app/features/team/application/team_controller.dart';
import 'package:sls_team/sls_team.dart';

import '../helpers.dart';
import '../widgets/harness.dart';

const cheap = PinCrypto(iterations: 2);

/// A saved team: admin «مدير» 2580, supervisor «مشرف» 1357, operator «مشغّل» 2468.
Future<InitialTeam> savedTeam({ApprovalPolicy policy = ApprovalPolicy.off}) async {
  final d = TeamDirectory(crypto: cheap);
  await d.setup('مدير', '2580');
  final admin = d.users.single;
  await d.addUser(admin, 'مشرف', Role.supervisor, '1357');
  await d.addUser(admin, 'مشغّل', Role.operator, '2468');
  return InitialTeam(directory: d.toJson(), approval: policy.toJson());
}

List<Override> teamOverrides(InitialTeam t) => [
  initialTeamProvider.overrideWithValue(t),
  pinCryptoProvider.overrideWithValue(cheap),
];

void main() {
  group('route guard', () {
    test('permission per route', () {
      expect(permissionFor('/'), isNull);
      expect(permissionFor('/library'), isNull);
      expect(permissionFor('/printers'), isNull);
      expect(permissionFor('/printers/queue'), isNull);
      expect(permissionFor('/printers/add'), Permission.printers);
      expect(permissionFor('/printers/edit/p1'), Permission.printers);
      expect(permissionFor('/editor/d1'), Permission.editTemplates);
      expect(permissionFor('/print/d1'), Permission.print);
      expect(permissionFor('/batch/d1'), Permission.print);
      expect(permissionFor('/settings'), Permission.settings);
      expect(permissionFor('/settings/sync'), Permission.settings);
      expect(permissionFor('/team/users'), Permission.users);
      expect(permissionFor('/team/audit'), Permission.viewAudit);
      expect(permissionFor('/data/s1'), Permission.editLibrary);
    });

    test('redirects', () async {
      const off = TeamState();
      expect(teamRedirect(off, Uri.parse('/settings')), isNull);
      final t = await savedTeam();
      final dir = TeamDirectory.fromJson((t.directory! as Map).cast(), crypto: cheap);
      final locked = TeamState(directory: dir);
      expect(teamRedirect(locked, Uri.parse('/editor/d1')), '/team/switch?from=%2Feditor%2Fd1');
      expect(teamRedirect(locked, Uri.parse('/team/switch')), isNull);
      final op = TeamState(directory: dir, current: dir.users.last);
      expect(teamRedirect(op, Uri.parse('/print/d1')), isNull);
      expect(
        teamRedirect(op, Uri.parse('/settings')),
        '/team/switch?need=settings&from=%2Fsettings',
      );
      final sup = TeamState(directory: dir, current: dir.users[1]);
      expect(teamRedirect(sup, Uri.parse('/editor/d1')), isNull);
      expect(teamRedirect(sup, Uri.parse('/team/audit')), isNull);
      expect(teamRedirect(sup, Uri.parse('/team/users')), startsWith('/team/switch?need=users'));
    });
  });

  test('controller: enable, persist, sign in/out, audit actor, disable', () async {
    final db = memoryDb();
    final c = ProviderContainer(
      overrides: [
        databaseProvider.overrideWithValue(db),
        pinCryptoProvider.overrideWithValue(cheap),
      ],
    );
    addTearDown(() async {
      c.dispose();
      await db.close();
      AuditActor.current = AuditActor.single;
    });
    final ctrl = c.read(teamProvider.notifier);
    expect(c.read(teamProvider).on, isFalse);
    expect(c.read(teamProvider).can(Permission.users), isTrue);
    final code = await ctrl.enable('أحمد', '2580');
    expect(code, hasLength(19));
    expect(c.read(teamProvider).current!.name, 'أحمد');
    expect(AuditActor.current, 'أحمد');
    final op = await ctrl.addUser('سالم', Role.operator, '2468');
    final saved = await SettingsRepository(db).read(TeamKeys.directory);
    expect('$saved', isNot(contains('2468')));
    await ctrl.signOut();
    expect(c.read(teamProvider).locked, isTrue);
    expect(c.read(teamProvider).can(Permission.print), isFalse);
    expect((await ctrl.signIn(op.id, '1111')).status, LoginStatus.wrongPin);
    expect((await ctrl.signIn(op.id, '2468')).ok, isTrue);
    expect(AuditActor.current, 'سالم');
    expect(c.read(teamProvider).can(Permission.print), isTrue);
    expect(c.read(teamProvider).can(Permission.editTemplates), isFalse);
    expect(() => ctrl.disable(), throwsA(isA<TeamException>()));
    expect(
      () => ctrl.setPolicy(const ApprovalPolicy(enabled: true)),
      throwsA(isA<TeamException>()),
    );
    final log = await AuditRepository(db).recent(actionPrefix: 'team.sign_in');
    expect(log.map((e) => (e.action, e.actor)), [
      ('team.sign_in', 'سالم'),
      ('team.sign_in.failed', AuditActor.single),
    ]);
    // Recovery code signs the admin back in.
    final r = await ctrl.recover(code, '3691');
    expect(r.result.ok, isTrue);
    expect(c.read(teamProvider).current!.name, 'أحمد');
    await ctrl.setPolicy(const ApprovalPolicy(enabled: true, maxLabels: 50));
    expect(
      ApprovalPolicy.fromJson(await SettingsRepository(db).read(TeamKeys.approval)).maxLabels,
      50,
    );
    await ctrl.disable();
    expect(c.read(teamProvider).on, isFalse);
    expect(AuditActor.current, AuditActor.single);
  });

  testWidgets('roles on: launch asks who; operator is sent back from settings', (t) async {
    final team = await savedTeam();
    final db = await pumpApp(t, size: const Size(1200, 900), overrides: teamOverrides(team));
    expect(find.byKey(const Key('team-sign-in')), findsOneWidget);
    await t.tap(find.byKey(const Key('team-user-مشغّل')));
    await settle(t, 2);
    await t.enterText(find.byKey(const Key('team-pin')), '0000');
    await t.tap(find.byKey(const Key('team-sign-in')));
    await settle(t);
    expect(find.byKey(const Key('team-error')), findsOneWidget);
    await t.enterText(find.byKey(const Key('team-pin')), '2468');
    await t.tap(find.byKey(const Key('team-sign-in')));
    await settle(t);
    expect(find.byKey(const Key('team-sign-in')), findsNothing, reason: 'signed in, at home');
    expect(find.byKey(const Key('user-button')), findsOneWidget);
    await t.tap(find.text('الإعدادات').last);
    await settle(t);
    expect(find.byKey(const Key('team-need')), findsOneWidget);
    await disposeApp(t, db);
    AuditActor.current = AuditActor.single;
  });
}
