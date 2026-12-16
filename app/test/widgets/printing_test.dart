import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:sls_app/app/app.dart';
import 'package:sls_app/app/app_settings.dart';
import 'package:sls_app/app/providers.dart';
import 'package:sls_app/app/router.dart';
import 'package:sls_app/data/repositories/audit_repository.dart';
import 'package:sls_app/data/repositories/design_repository.dart';
import 'package:sls_app/data/repositories/print_job_repository.dart';
import 'package:sls_app/data/repositories/printer_repository.dart';
import 'package:sls_app/features/printing/application/flutter_rasterizer.dart';
import 'package:sls_app/features/printing/application/print_service.dart';
import 'package:sls_app/features/printing/application/printing_providers.dart';
import 'package:sls_layout/sls_layout.dart';

import '../helpers.dart';
import '../printing/fakes.dart';
import 'harness.dart';

void main() {
  testWidgets('add a TCP printer from the printers page', (t) async {
    final db = await pumpApp(t, settings: const AppSettings(locale: Locale('en')));
    await t.tap(find.text('Printers').first);
    await settle(t);
    expect(find.textContaining('No printers yet'), findsOneWidget);
    await t.tap(find.byKey(const Key('add-printer')));
    await settle(t);
    await t.tap(find.byKey(const Key('manual-setup')));
    await settle(t);
    await t.tap(find.byKey(const Key('transport')));
    await settle(t);
    await t.tap(find.text('Network (TCP 9100)').last);
    await settle(t);
    await t.enterText(find.byKey(const Key('field-host')), '192.168.1.50');
    await t.tap(find.byKey(const Key('save-printer')));
    await settle(t);
    expect(find.text('Zebra TLP 2844'), findsOneWidget);
    final saved = await t.runAsync(() => PrinterRepository(db, AuditRepository(db)).all());
    expect(saved!.single.info.transportParams['host'], '192.168.1.50');
    expect(saved.single.profile.widthHmm, 5000);
    await disposeApp(t, db);
  });

  testWidgets('print page shows the 1-bit preview and sends through the transport', (t) async {
    t.view.physicalSize = const Size(1400, 1000);
    t.view.devicePixelRatio = 1;
    addTearDown(t.view.reset);
    final db = memoryDb();
    final audit = AuditRepository(db);
    final designs = DesignRepository(db, audit);
    final transport = MemoryTransport();
    await t.runAsync(() async {
      await PrinterRepository(db, audit).save(tcpPrinter());
      await designs.create(
        TemplateCatalog.byId('product_50x25')!.instantiate(id: 'd1', name: 'Milk'),
      );
    });
    await t.pumpWidget(
      ProviderScope(
        overrides: [
          databaseProvider.overrideWithValue(db),
          initialSettingsProvider.overrideWithValue(const AppSettings(locale: Locale('en'))),
          printServiceProvider.overrideWith(
            (ref) => PrintService(
              designs: designs,
              jobs: PrintJobRepository(db, audit),
              printers: PrinterRepository(db, audit),
              audit: audit,
              rasterizerFor: (_) async => FlutterLabelRasterizer(),
              transportFor: (_) => transport,
            ),
          ),
        ],
        child: const SlsApp(),
      ),
    );
    await settle(t);
    ProviderScope.containerOf(t.element(find.byType(SlsApp))).read(routerProvider).go('/print/d1');
    for (var i = 0; i < 6; i++) {
      await settle(t);
    }
    expect(find.byKey(const Key('print-bitmap')), findsOneWidget);
    expect(find.byKey(const Key('print-path')), findsOneWidget);
    await t.tap(find.byKey(const Key('do-print')));
    for (var i = 0; i < 3; i++) {
      await settle(t);
    }
    expect(transport.sent, hasLength(1));
    expect(find.textContaining('Sent ${transport.sent.single.length} bytes'), findsOneWidget);
    final jobs = await t.runAsync(() => db.select(db.printJobs).get());
    expect(jobs!.single.status, 'done');
    await disposeApp(t, db);
  });
}
