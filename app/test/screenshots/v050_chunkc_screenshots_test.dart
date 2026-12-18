import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:sls_app/app/app.dart';
import 'package:sls_app/app/version.dart';
import 'package:sls_app/data/repositories/audit_repository.dart';
import 'package:sls_app/data/repositories/printer_repository.dart';
import 'package:sls_app/features/lan/application/lan_providers.dart';
import 'package:sls_app/features/queue/application/batch_queue_source.dart';
import 'package:sls_app/features/queue/application/queue_providers.dart';
import 'package:sls_app/features/update/update_providers.dart';
import 'package:sls_integration/sls_integration.dart';
import 'package:sls_printing/sls_printing.dart';

import '../golden/golden_support.dart';
import '../printing/fakes.dart';
import '../smart/smart_test_utils.dart' show tapKey;
import '../v040/lan_test.dart' show hostOverrides;
import '../v050/update_test.dart' show FakeHttp;
import '../widgets/harness.dart';
import 'screenshots_test.dart' show dir, shoot;

/// v0.5.0 chunk C renders (Arabic): print queue, trusted phones, update
/// check. Runs only with SLS_SHOTS_DIR.
void main() {
  setUpAll(loadAppFonts);
  const phone = Size(412, 915), desk = Size(1440, 900);
  final skip = dir == null;
  final at = DateTime(2026, 12, 18, 18);

  QueueJob job(String id, String title, QueueJobState s, int sent, int total, {String p = 'p1'}) =>
      QueueJob(
        id: id,
        printerId: p,
        title: title,
        totalUnits: total,
        sentUnits: sent,
        sentLabels: sent * 2,
        createdAt: at,
        state: s,
        spec: BatchQueueSpec(designId: 'd1', sourceId: 'src').toJson(),
      );

  testWidgets(
    'Print queue',
    (t) => shoot(
      t,
      'v050_queue',
      phone,
      path: '/printers/queue',
      seedMore: (db) => PrinterRepository(
        db,
        AuditRepository(db),
      ).save(printerIn(PrinterLanguage.tspl, id: 'p2', verified: true)),
      overrides: [
        queueStoreProvider.overrideWithValue(
          MemoryQueueStore([
            job('a', 'أسعار الألبان — 12٬000 صف', QueueJobState.paused, 4300, 12000),
            QueueJob(
              id: 'b',
              printerId: 'p1',
              title: 'ملصق منتج 58×40',
              totalUnits: 300,
              sentUnits: 150,
              sentLabels: 150,
              skippedUnits: 2,
              createdAt: at,
              state: QueueJobState.failed,
              error: 'Bluetooth write_failed: broken pipe after 512 bytes',
              uncertain: const UncertainRange(150, 50, labels: 50),
              spec: const BatchQueueSpec(designId: 'd1', sourceId: 'src').toJson(),
            ),
            job('c', 'سعر الرف 40×30', QueueJobState.done, 40, 40, p: 'p2'),
          ]),
        ),
      ],
    ),
    skip: skip,
  );

  testWidgets(
    'Trusted phones (Windows settings)',
    (t) => shoot(
      t,
      'v050_lan_trusted',
      desk,
      path: '/settings',
      overrides: hostOverrides(),
      before: () async {
        final c = ProviderScope.containerOf(t.element(find.byType(SlsApp)));
        await t.ensureVisible(find.byKey(const Key('lan-host-switch')));
        await settle(t);
        await tapKey(t, 'lan-host-switch');
        final reg = c.read(lanHostControllerProvider.notifier).host!.registry;
        reg.issue('هاتف الكاشير (Android)');
        reg.issue('جوال المستودع');
        await settle(t);
        await t.ensureVisible(find.byKey(const Key('lan-trusted')));
        await settle(t);
      },
    ),
    skip: skip,
  );

  testWidgets(
    'Update check',
    (t) => shoot(
      t,
      'v050_update',
      phone,
      path: '/settings',
      overrides: [
        updateHttpProvider.overrideWithValue(FakeHttp().call),
        updateCheckerProvider.overrideWith(
          (ref) => UpdateChecker(
            current: AppVersion.tryParse(appVersion)!,
            target: UpdateTarget.androidArm64,
            get: ref.watch(updateHttpProvider),
          ),
        ),
        updateClockProvider.overrideWithValue(() => at),
      ],
      before: () async {
        await t.ensureVisible(find.byKey(const Key('update-switch')));
        await tapKey(t, 'update-switch');
        await settle(t);
        await t.ensureVisible(find.byKey(const Key('update-download')));
        await t.drag(find.byType(Scrollable).first, const Offset(0, -120));
        await settle(t);
      },
    ),
    skip: skip,
  );
}
