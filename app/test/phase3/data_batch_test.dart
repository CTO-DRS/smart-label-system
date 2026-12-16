import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:sls_app/app/app.dart';
import 'package:sls_app/app/app_settings.dart';
import 'package:sls_app/app/providers.dart';
import 'package:sls_app/app/router.dart';
import 'package:sls_app/data/repositories/audit_repository.dart';
import 'package:sls_app/data/repositories/data_source_repository.dart';
import 'package:sls_app/data/repositories/design_repository.dart';
import 'package:sls_app/data/repositories/print_job_repository.dart';
import 'package:sls_app/data/repositories/printer_repository.dart';
import 'package:sls_app/features/batch/application/batch_print_service.dart';
import 'package:sls_app/features/data/application/data_import_service.dart';
import 'package:sls_app/features/printing/application/flutter_rasterizer.dart';
import 'package:sls_layout/sls_layout.dart';

import '../helpers.dart';
import '../printing/fakes.dart';
import '../widgets/harness.dart';

const table =
    'name_ar\tname_en\tprice\tbarcode\tsku\n'
    'حليب\tMilk\t5.50\t6281007031233\tM-1\n'
    'خبز\tBread\t2\t6281007031233\tB-2\n'
    'تمر\tDates\t18.75\t6281007031233\tD-3';

Future<void> go(WidgetTester t, String path) async {
  ProviderScope.containerOf(t.element(find.byType(SlsApp))).read(routerProvider).go(path);
  for (var i = 0; i < 4; i++) {
    await settle(t);
  }
}

void main() {
  testWidgets('paste a table from Excel → stored data source with its records', (t) async {
    final db = await pumpApp(t, settings: const AppSettings(locale: Locale('en')));
    await t.tap(find.text('Data').first);
    await settle(t);
    expect(find.textContaining('No data yet'), findsOneWidget);
    await t.tap(find.byKey(const Key('data-paste')));
    await settle(t);
    await t.enterText(find.byKey(const Key('paste-name')), 'Dairy');
    await t.enterText(find.byKey(const Key('paste-text')), table);
    await t.tap(find.byKey(const Key('paste-ok')));
    for (var i = 0; i < 3; i++) {
      await settle(t);
    }
    expect(find.text('3 records'), findsWidgets);
    expect(find.text('حليب'), findsOneWidget);
    expect(find.byKey(const Key('source-batch')), findsOneWidget);
    final stored = await t.runAsync(
      () => DataSourceRepository(db, AuditRepository(db)).watchAll().first,
    );
    expect(stored!.single.name, 'Dairy');
    expect(stored.single.columns, ['name_ar', 'name_en', 'price', 'barcode', 'sku']);
    await go(t, Routes.data);
    expect(find.byKey(ValueKey('source-${stored.single.id}')), findsOneWidget);
    await disposeApp(t, db);
  });

  testWidgets('batch print: auto-mapped columns, preview per record, confirm, send', (t) async {
    t.view.physicalSize = const Size(1400, 1000);
    t.view.devicePixelRatio = 1;
    addTearDown(t.view.reset);
    final db = memoryDb();
    final audit = AuditRepository(db);
    final designs = DesignRepository(db, audit);
    final transport = MemoryTransport();
    final sourceId = await t.runAsync(() async {
      await PrinterRepository(db, audit).save(tcpPrinter());
      await designs.create(
        TemplateCatalog.byId('product_50x25')!.instantiate(id: 'd1', name: 'Milk'),
      );
      return DataSourceRepository(db, audit).save('Dairy', DataImportService.parseText(table));
    });
    await t.pumpWidget(
      ProviderScope(
        overrides: [
          databaseProvider.overrideWithValue(db),
          initialSettingsProvider.overrideWithValue(const AppSettings(locale: Locale('en'))),
          batchPrintServiceProvider.overrideWith(
            (ref) => BatchPrintService(
              designs: designs,
              jobs: PrintJobRepository(db, audit),
              rasterizerFor: (_) async => FlutterLabelRasterizer(),
              transportFor: (_) => transport,
            ),
          ),
        ],
        child: const SlsApp(),
      ),
    );
    await settle(t);
    await go(t, '/batch/d1?source=$sourceId');
    expect(find.byKey(const Key('batch-preview')), findsOneWidget);
    expect(find.text('Record 1 of 3'), findsOneWidget);
    await t.tap(find.byKey(const Key('batch-next')));
    await settle(t);
    expect(find.text('Record 2 of 3'), findsOneWidget);
    expect(find.byKey(const Key('batch-print')), findsOneWidget);
    await t.tap(find.byKey(const Key('batch-printer')));
    await settle(t);
    await t.tap(find.text('Zebra TLP 2844').last);
    await settle(t);
    expect(find.text('3 records → 3 labels'), findsOneWidget);
    await t.tap(find.byKey(const Key('batch-print')));
    await settle(t);
    await t.tap(find.byKey(const Key('batch-confirm')));
    for (var i = 0; i < 6; i++) {
      await settle(t);
    }
    expect(transport.sent, isNotEmpty, reason: 'labels sent through the transport');
    expect(find.textContaining('Printed 3 labels'), findsOneWidget);
    final jobs = await t.runAsync(() => db.select(db.printJobs).get());
    expect(jobs!.single.recordCount, 3);
    expect(jobs.single.sourceId, sourceId);
    final items = await t.runAsync(() => db.select(db.printJobItems).get());
    expect(items, hasLength(3));
    await disposeApp(t, db);
  });
}
