import 'dart:typed_data';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:sls_app/app/app.dart';
import 'package:sls_app/app/app_settings.dart';
import 'package:sls_app/app/providers.dart';
import 'package:sls_app/app/router.dart';
import 'package:sls_app/data/db/database.dart';
import 'package:sls_app/data/repositories/audit_repository.dart';
import 'package:sls_app/data/repositories/data_source_repository.dart';
import 'package:sls_app/data/repositories/design_repository.dart';
import 'package:sls_app/data/repositories/printer_repository.dart';
import 'package:sls_app/features/data/application/data_import_service.dart';
import 'package:sls_app/features/queue/application/batch_queue_source.dart';
import 'package:sls_app/features/queue/application/queue_providers.dart';
import 'package:sls_layout/sls_layout.dart';
import 'package:sls_printing/sls_printing.dart';

import '../helpers.dart';
import '../printing/fakes.dart';
import '../widgets/harness.dart';

const table =
    'name_ar\tname_en\tprice\tbarcode\tsku\n'
    'حليب\tMilk\t5.50\t6281007031233\tM-1\n'
    'خبز\tBread\t2\t6281007031233\tB-2\n'
    'تمر\tDates\t18.75\t6281007031233\tD-3';

/// Records each write; the first [failWrites] writes break midway.
class FlakyTransport implements PrinterTransport {
  int failWrites = 0;
  final sent = <Uint8List>[];
  @override
  String get describe => 'flaky://';
  @override
  Future<void> open() async {}
  @override
  Future<int> write(Uint8List b) async {
    if (failWrites > 0) {
      failWrites--;
      throw TransportException('connection reset'); // bytes sent unknown
    }
    sent.add(b);
    return b.length;
  }

  @override
  Future<void> close() async {}
}

Future<(AppDatabase, String)> seed(WidgetTester t) async {
  final db = memoryDb();
  final audit = AuditRepository(db);
  final id = await t.runAsync(() async {
    await PrinterRepository(db, audit).save(tcpPrinter());
    await DesignRepository(
      db,
      audit,
    ).create(TemplateCatalog.byId('product_50x25')!.instantiate(id: 'd1', name: 'أسعار الألبان'));
    return DataSourceRepository(db, audit).save('Dairy', DataImportService.parseText(table));
  });
  return (db, id!);
}

Future<void> pump(WidgetTester t, AppDatabase db, FlakyTransport tr, QueueStore store) async {
  t.view.physicalSize = const Size(1400, 1000);
  t.view.devicePixelRatio = 1;
  addTearDown(t.view.reset);
  await t.pumpWidget(
    ProviderScope(
      overrides: [
        databaseProvider.overrideWithValue(db),
        initialSettingsProvider.overrideWithValue(const AppSettings(locale: Locale('ar'))),
        queueStoreProvider.overrideWithValue(store),
        queueDepsProvider.overrideWithValue(
          QueueDeps(
            rasterizerFor: (_) async => BoxRasterizer(),
            transportFor: (_) => tr,
            systemPrinterFor: (_) => FakeSystemPrinter(),
          ),
        ),
      ],
      child: const SlsApp(),
    ),
  );
  await settle(t);
}

Future<void> goTo(WidgetTester t, String path) async {
  ProviderScope.containerOf(t.element(find.byType(SlsApp))).read(routerProvider).go(path);
  for (var i = 0; i < 4; i++) {
    await settle(t);
  }
}

void main() {
  testWidgets('batch «إلى الطابور» → queue screen → job prints all rows', (t) async {
    final (db, sourceId) = await seed(t);
    final tr = FlakyTransport();
    await pump(t, db, tr, MemoryQueueStore());
    await goTo(t, '/batch/d1?source=$sourceId');
    await t.tap(find.byKey(const Key('batch-queue')));
    await settle(t);
    expect(find.textContaining('سيُرسَل 3 صفاً'), findsOneWidget);
    await t.tap(find.byKey(const Key('queue-confirm')));
    for (var i = 0; i < 4; i++) {
      await settle(t);
    }
    expect(find.text('طابور الطباعة'), findsWidgets);
    expect(find.text('اكتمل'), findsOneWidget);
    expect(find.text('3 من 3 صفاً · 3 ملصقاً'), findsOneWidget);
    expect(tr.sent, hasLength(1), reason: 'three rows fit one chunk');
    await t.tap(find.byKey(const Key('queue-clear')));
    await settle(t);
    expect(find.textContaining('لا توجد مهام'), findsOneWidget);
    await disposeApp(t, db);
  });

  testWidgets('a chunk cut midway waits for the user; «طُبع بعضها» continues from that row', (
    t,
  ) async {
    final (db, sourceId) = await seed(t);
    final tr = FlakyTransport()..failWrites = 1;
    final store = MemoryQueueStore();
    await pump(t, db, tr, store);
    final q = await t.runAsync(
      () => ProviderScope.containerOf(
        t.element(find.byType(SlsApp)),
      ).read(queueEngineProvider.future),
    );
    await t.runAsync(() async {
      final j = await q!.enqueue(
        printerId: 'p1',
        title: 'أسعار الألبان',
        totalUnits: 3,
        chunkUnits: 3,
        spec: BatchQueueSpec(designId: 'd1', sourceId: sourceId).toJson(),
      );
      await q.idle();
      return j;
    });
    await goTo(t, Routes.queue);
    expect(find.text('تعذّر الإكمال'), findsOneWidget);
    expect(find.byKey(const Key('queue-uncertain')), findsOneWidget);
    expect(find.textContaining('من 1 إلى 3 (3 ملصقاً)'), findsOneWidget);
    expect(find.byKey(const Key('queue-retry')), findsNothing, reason: 'no silent resend');
    expect(find.byKey(const Key('queue-badge')), findsWidgets);
    expect(tr.sent, isEmpty);
    await t.tap(find.byKey(const Key('queue-some-printed')));
    await settle(t);
    await t.enterText(find.byKey(const Key('queue-from-row')), '3');
    await t.tap(find.byKey(const Key('queue-from-row-ok')));
    await settle(t);
    await t.runAsync(q!.idle);
    await settle(t);
    expect(find.text('اكتمل'), findsOneWidget);
    expect(tr.sent, hasLength(1));
    expect(q.jobs.single.sentUnits, 3);
    expect(find.byKey(const Key('queue-badge')), findsNothing);
    await disposeApp(t, db);
  });

  testWidgets('after a restart a job cut mid-send shows the question, not a resend', (t) async {
    final (db, sourceId) = await seed(t);
    final tr = FlakyTransport();
    final store = MemoryQueueStore([
      QueueJob(
        id: 'old',
        printerId: 'p1',
        title: 'أسعار الألبان',
        totalUnits: 3,
        sentUnits: 1,
        sentLabels: 1,
        createdAt: DateTime.utc(2026, 12, 18),
        state: QueueJobState.printing,
        uncertain: const UncertainRange(1, 2, labels: 2),
        spec: BatchQueueSpec(designId: 'd1', sourceId: sourceId).toJson(),
      ),
    ]);
    await pump(t, db, tr, store);
    await goTo(t, Routes.queue);
    expect(find.textContaining('توقّف التطبيق أثناء الإرسال'), findsOneWidget);
    expect(find.textContaining('من 2 إلى 3'), findsOneWidget);
    await t.tap(find.byKey(const Key('queue-all-printed')));
    await settle(t);
    expect(find.text('اكتمل'), findsOneWidget);
    expect(find.text('3 من 3 صفاً · 3 ملصقاً'), findsOneWidget);
    expect(tr.sent, isEmpty, reason: 'the user said those printed');
    await disposeApp(t, db);
  });
}
