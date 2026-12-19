import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:sls_app/app/app.dart';
import 'package:sls_app/app/app_settings.dart';
import 'package:sls_app/app/providers.dart';
import 'package:sls_app/data/db/database.dart';
import 'package:sls_app/data/repositories/audit_repository.dart';
import 'package:sls_app/data/repositories/design_repository.dart';
import 'package:sls_app/data/repositories/print_job_repository.dart';
import 'package:sls_app/data/repositories/printer_repository.dart';
import 'package:sls_app/features/printing/application/flutter_rasterizer.dart';
import 'package:sls_app/features/printing/application/print_service.dart';
import 'package:sls_app/features/printing/application/printing_providers.dart';
import 'package:sls_app/features/queue/application/queue_providers.dart';
import 'package:sls_printing/sls_printing.dart';
import 'package:sls_team/sls_team.dart';

import '../printing/fakes.dart';
import '../v050/queue_ui_test.dart' show FlakyTransport, goTo, seed;
import '../widgets/harness.dart';
import 'team_test.dart' show savedTeam, teamOverrides;

Future<void> pump(WidgetTester t, AppDatabase db, FlakyTransport tr, ApprovalPolicy policy) async {
  t.view.physicalSize = const Size(1400, 1000);
  t.view.devicePixelRatio = 1;
  addTearDown(t.view.reset);
  final team = await t.runAsync(() => savedTeam(policy: policy));
  final audit = AuditRepository(db);
  await t.pumpWidget(
    ProviderScope(
      overrides: [
        databaseProvider.overrideWithValue(db),
        initialSettingsProvider.overrideWithValue(const AppSettings(locale: Locale('ar'))),
        ...teamOverrides(team!),
        queueStoreProvider.overrideWithValue(MemoryQueueStore()),
        queueDepsProvider.overrideWithValue(
          QueueDeps(
            rasterizerFor: (_) async => BoxRasterizer(),
            transportFor: (_) => tr,
            systemPrinterFor: (_) => FakeSystemPrinter(),
          ),
        ),
        printServiceProvider.overrideWith(
          (ref) => PrintService(
            designs: DesignRepository(db, audit),
            jobs: PrintJobRepository(db, audit),
            printers: PrinterRepository(db, audit),
            audit: audit,
            rasterizerFor: (_) async => FlutterLabelRasterizer(),
            transportFor: (_) => tr,
          ),
        ),
      ],
      child: const SlsApp(),
    ),
  );
  await settle(t);
}

Future<void> signIn(WidgetTester t, String name, String pin) async {
  await t.tap(find.byKey(Key('team-user-$name')));
  await settle(t, 2);
  await t.enterText(find.byKey(const Key('team-pin')), pin);
  await t.tap(find.byKey(const Key('team-sign-in')));
  await settle(t);
}

Future<void> settleMore(WidgetTester t) async {
  for (var i = 0; i < 4; i++) {
    await settle(t);
  }
}

void main() {
  tearDown(() => AuditActor.current = AuditActor.single);

  testWidgets('operator batch over the limit waits in the queue until a supervisor approves', (
    t,
  ) async {
    final (db, sourceId) = await seed(t);
    final tr = FlakyTransport();
    await pump(t, db, tr, const ApprovalPolicy(enabled: true, maxLabels: 2));
    await signIn(t, 'مشغّل', '2468');
    await goTo(t, '/batch/d1?source=$sourceId');
    await t.tap(find.byKey(const Key('batch-queue')));
    await settle(t);
    await t.tap(find.byKey(const Key('queue-confirm')));
    await settleMore(t);
    expect(find.text('بانتظار الموافقة'), findsOneWidget);
    expect(find.text('طلبها مشغّل'), findsOneWidget);
    expect(tr.sent, isEmpty);
    await t.tap(find.byKey(const Key('queue-approve')));
    await settle(t);
    expect(find.byKey(const Key('approval-dialog')), findsOneWidget);
    await t.enterText(find.byKey(const Key('approval-pin')), '9999');
    await t.tap(find.byKey(const Key('approval-ok')));
    await settle(t);
    expect(find.textContaining('رمز خاطئ'), findsOneWidget);
    await t.enterText(find.byKey(const Key('approval-pin')), '2580'); // admin (first approver)
    await t.tap(find.byKey(const Key('approval-ok')));
    await settleMore(t);
    expect(find.text('اكتمل'), findsOneWidget);
    expect(find.text('طلبها مشغّل · وافق مدير'), findsOneWidget);
    expect(tr.sent, hasLength(1));
    final log = await t.runAsync(() => AuditRepository(db).recent(actionPrefix: 'print.'));
    final actions = {for (final e in log!) e.action: e.actor};
    expect(actions['print.queued'], 'مشغّل');
    expect(actions['print.approved'], 'مشغّل', reason: 'signed-in user; approver in details');
    expect(actions['print.queue_done'], 'مشغّل');
    final approved = log.firstWhere((e) => e.action == 'print.approved');
    expect(jsonDecode(approved.detailsJson)['approver'], 'مدير');
    await disposeApp(t, db);
  });

  testWidgets('a listed design asks for approval before a direct print; cancel sends nothing', (
    t,
  ) async {
    final (db, _) = await seed(t);
    final tr = FlakyTransport();
    await pump(t, db, tr, const ApprovalPolicy(enabled: true, templateIds: {'d1'}));
    await signIn(t, 'مشغّل', '2468');
    await goTo(t, '/print/d1');
    await t.tap(find.byKey(const Key('do-print')));
    await settle(t);
    expect(find.text('هذا التصميم يحتاج موافقة قبل الطباعة.'), findsOneWidget);
    await t.tap(find.text('إلغاء'));
    await settleMore(t);
    expect(tr.sent, isEmpty);
    await t.tap(find.byKey(const Key('do-print')));
    await settle(t);
    await t.tap(find.byKey(const Key('approval-user')));
    await settle(t, 2);
    await t.tap(find.text('مشرف · مشرف').last);
    await settle(t, 2);
    await t.enterText(find.byKey(const Key('approval-pin')), '1357');
    await t.tap(find.byKey(const Key('approval-ok')));
    await settleMore(t);
    expect(tr.sent, hasLength(1));
    await disposeApp(t, db);
  });
}
