import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:sls_app/app/app.dart';
import 'package:sls_app/app/app_settings.dart';
import 'package:sls_app/app/router.dart';
import 'package:sls_app/data/db/database.dart';
import 'package:sls_app/data/repositories/audit_repository.dart';
import 'package:sls_app/data/repositories/design_repository.dart';
import 'package:sls_app/data/repositories/print_job_repository.dart';
import 'package:sls_app/data/repositories/printer_repository.dart';
import 'package:sls_app/features/printing/application/print_service.dart';
import 'package:sls_app/features/printing/application/printer_discovery.dart';
import 'package:sls_app/features/printing/application/printing_providers.dart';
import 'package:sls_printing/sls_printing.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../helpers.dart';
import '../printing/fakes.dart';
import 'harness.dart';

void main() {
  late MemoryTransport transport;
  late FakeSystemPrinter system;

  Future<AppDatabase> open(WidgetTester t) async {
    final db = memoryDb();
    final audit = AuditRepository(db);
    transport = MemoryTransport();
    system = FakeSystemPrinter();
    await pumpApp(
      t,
      db: db,
      size: const Size(1400, 1100),
      settings: const AppSettings(locale: Locale('en')),
      overrides: [
        printerScannerProvider.overrideWithValue(const FakeScanner(sampleWindowsPrinters)),
        printServiceProvider.overrideWithValue(
          PrintService(
            designs: DesignRepository(db, audit),
            jobs: PrintJobRepository(db, audit),
            printers: PrinterRepository(db, audit),
            audit: audit,
            rasterizerFor: (_) async => BoxRasterizer(),
            transportFor: (_) => transport,
            systemPrinterFor: (_) => system,
          ),
        ),
      ],
    );
    ProviderScope.containerOf(
      t.element(find.byType(SlsApp)),
    ).read(routerProvider).go('/printers/add');
    for (var i = 0; i < 20 && find.byKey(const Key('found-TSC TE200')).evaluate().isEmpty; i++) {
      await settle(t, 4);
    }
    return db;
  }

  testWidgets('scan shows a suggestion with confidence per printer', (t) async {
    final db = await open(t);
    expect(find.text('Suggested: TSPL / TSPL2 (TSC)'), findsOneWidget);
    expect(find.text('Suggested: ZPL II'), findsOneWidget);
    expect(find.text('Suggested: System driver (any printer)'), findsNWidgets(2));
    expect(find.text('High confidence · 85%'), findsOneWidget);
    expect(find.text('Low confidence · 30%'), findsOneWidget);
    await disposeApp(t, db);
  });

  testWidgets('TSC: test & confirm -> yes locks a verified TSPL printer', (t) async {
    final db = await open(t);
    await t.tap(find.byKey(const Key('found-TSC TE200')));
    await settle(t);
    expect(find.text('Set up the printer'), findsOneWidget);
    await t.tap(find.byKey(const Key('test-confirm')));
    await settle(t);
    expect(find.text('Did the test label print correctly?'), findsOneWidget);
    expect(String.fromCharCodes(transport.sent.single), startsWith('SIZE 50 mm,25 mm\r\n'));
    await t.tap(find.byKey(const Key('printed-yes')));
    await settle(t);
    final saved = (await t.runAsync(() => PrinterRepository(db, AuditRepository(db)).all()))!;
    expect(saved.single.info.language, PrinterLanguage.tspl);
    expect(saved.single.isVerified, isTrue);
    expect(saved.single.isDefault, isTrue);
    expect(find.text('Verified'), findsOneWidget);
    await disposeApp(t, db);
  });

  testWidgets('Brother: "no" keeps the wizard open; save without testing stays unverified', (
    t,
  ) async {
    final db = await open(t);
    await t.tap(find.byKey(const Key('found-Brother QL-800')));
    await settle(t);
    await t.tap(find.byKey(const Key('test-confirm')));
    await settle(t);
    expect(system.printed.single.single.widthHmm, 6200);
    await t.tap(find.byKey(const Key('printed-no')));
    await settle(t);
    expect(find.textContaining('Try another language'), findsOneWidget);
    await t.tap(find.text('Continue').last);
    await settle(t);
    expect(find.text('Set up the printer'), findsOneWidget);
    await t.tap(find.byKey(const Key('save-untested')));
    await settle(t);
    final saved = (await t.runAsync(() => PrinterRepository(db, AuditRepository(db)).all()))!;
    expect(saved.single.info.language, PrinterLanguage.systemDriver);
    expect(saved.single.isVerified, isFalse);
    expect(
      find.text('Unverified on hardware').evaluate().isNotEmpty ||
          find.byKey(Key('verify-${saved.single.info.id}')).evaluate().isNotEmpty,
      isTrue,
    );
    await disposeApp(t, db);
  });

  testWidgets('language override: pick ZPL for an unknown printer', (t) async {
    final db = await open(t);
    await t.tap(find.byKey(const Key('found-Office printer')));
    await settle(t);
    await t.tap(find.byKey(const Key('language-picker')));
    await settle(t);
    await t.tap(find.text('ZPL II').last);
    await settle(t);
    await t.tap(find.byKey(const Key('save-untested')));
    await settle(t);
    final saved = (await t.runAsync(() => PrinterRepository(db, AuditRepository(db)).all()))!;
    expect(saved.single.info.language, PrinterLanguage.zpl);
    expect(saved.single.detectedAs, endsWith('(user: zpl)'));
    await disposeApp(t, db);
  });
}
