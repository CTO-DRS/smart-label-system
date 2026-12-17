import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:sls_app/app/app.dart';
import 'package:sls_app/app/app_settings.dart';
import 'package:sls_app/app/router.dart';
import 'package:sls_app/data/db/database.dart';
import 'package:sls_app/data/repositories/audit_repository.dart';
import 'package:sls_app/data/repositories/design_repository.dart';
import 'package:sls_app/data/repositories/print_job_repository.dart';
import 'package:sls_app/data/repositories/printer_repository.dart';
import 'package:sls_app/features/printing/application/bluetooth_discovery.dart';
import 'package:sls_app/features/printing/application/print_service.dart';
import 'package:sls_app/features/printing/application/printer_discovery.dart';
import 'package:sls_app/features/printing/application/printing_providers.dart';
import 'package:sls_printing/sls_printing.dart';

import '../helpers.dart';
import '../printing/fakes.dart';
import '../widgets/harness.dart';

/// Bluetooth scanner with fixed paired and nearby devices (no plugin).
class FakeBluetoothScanner implements BluetoothScanner {
  FakeBluetoothScanner({required this.pairedScan, required this.nearbyScan});
  final BluetoothScan pairedScan, nearbyScan;
  int discoverCalls = 0;

  @override
  bool get available => true;

  @override
  Future<BluetoothScan> paired() async => pairedScan;

  @override
  Future<BluetoothScan> discover() async {
    discoverCalls++;
    return nearbyScan;
  }
}

/// What a phone with two paired printers and one nearby printer might see.
final samplePaired = BluetoothScan([
  bluetoothPrinter('DC:0D:51:5F:43:3E', name: 'MTP-II'),
  bluetoothPrinter('00:11:22:33:44:55', name: 'InnerPrinter'),
], bleOnlySkipped: 1);
final sampleNearby = BluetoothScan([
  bluetoothPrinter('DC:0D:51:5F:43:3E', name: 'MTP-II'), // already paired: not repeated
  bluetoothPrinter('66:77:88:99:AA:BB', name: 'TSC Alpha-3R'),
]);

void main() {
  late MemoryTransport transport;
  late FakeBluetoothScanner bt;
  final used = <PrinterInfo>[];

  Future<AppDatabase> open(WidgetTester t, {BluetoothScan? paired, Locale locale = const Locale('en')}) async {
    final db = memoryDb();
    final audit = AuditRepository(db);
    transport = MemoryTransport();
    used.clear();
    bt = FakeBluetoothScanner(pairedScan: paired ?? samplePaired, nearbyScan: sampleNearby);
    await pumpApp(
      t,
      db: db,
      size: const Size(1400, 1400),
      settings: AppSettings(locale: locale),
      overrides: [
        printerScannerProvider.overrideWithValue(const FakeScanner([])),
        bluetoothScannerProvider.overrideWithValue(bt),
        printServiceProvider.overrideWithValue(
          PrintService(
            designs: DesignRepository(db, audit),
            jobs: PrintJobRepository(db, audit),
            printers: PrinterRepository(db, audit),
            audit: audit,
            rasterizerFor: (_) async => BoxRasterizer(),
            transportFor: (p) {
              used.add(p);
              return transport;
            },
            systemPrinterFor: (_) => FakeSystemPrinter(),
          ),
        ),
      ],
    );
    ProviderScope.containerOf(t.element(find.byType(SlsApp))).read(routerProvider).go('/printers/add');
    for (var i = 0; i < 20 && find.byKey(const Key('bt-section')).evaluate().isEmpty; i++) {
      await settle(t, 4);
    }
    await settle(t);
    return db;
  }

  testWidgets('paired Bluetooth printers show with low-confidence suggestions', (t) async {
    final db = await open(t);
    expect(find.text('Bluetooth printers'), findsOneWidget);
    expect(find.byKey(const Key('found-MTP-II')), findsOneWidget);
    expect(find.byKey(const Key('found-InnerPrinter')), findsOneWidget);
    expect(find.text('Bluetooth · \u2066DC:0D:51:5F:43:3E\u2069'), findsOneWidget);
    expect(find.text('Suggested: ESC/POS (raster)'), findsNWidgets(2));
    expect(find.textContaining('Low confidence'), findsNWidgets(2));
    expect(find.byKey(const Key('bt-ble-skipped')), findsOneWidget);
    await disposeApp(t, db);
  });

  testWidgets('search nearby adds unpaired devices once', (t) async {
    final db = await open(t);
    await t.tap(find.byKey(const Key('bt-search')));
    await settle(t);
    expect(bt.discoverCalls, 1);
    expect(find.text('Nearby (not paired)'), findsOneWidget);
    expect(find.byKey(const Key('found-MTP-II')), findsOneWidget);
    expect(find.byKey(const Key('found-TSC Alpha-3R')), findsOneWidget);
    expect(find.text('Suggested: TSPL / TSPL2 (TSC)'), findsOneWidget);
    await disposeApp(t, db);
  });

  testWidgets('test & confirm prints ESC/POS over Bluetooth and saves a verified printer', (t) async {
    final db = await open(t);
    await t.tap(find.byKey(const Key('found-MTP-II')));
    await settle(t);
    expect(find.text('Set up the printer'), findsOneWidget);
    await t.tap(find.byKey(const Key('test-confirm')));
    await settle(t);
    expect(find.text('Did the test label print correctly?'), findsOneWidget);
    expect(transport.sent.single.take(2), [0x1B, 0x40]); // ESC @
    expect(used.single.transport, TransportKind.bluetooth);
    expect(used.single.transportParams['btAddress'], 'DC:0D:51:5F:43:3E');
    await t.tap(find.byKey(const Key('printed-yes')));
    await settle(t);
    final saved = (await t.runAsync(() => PrinterRepository(db, AuditRepository(db)).all()))!;
    expect(saved.single.info.transport, TransportKind.bluetooth);
    expect(saved.single.info.language, PrinterLanguage.escpos);
    expect(saved.single.isVerified, isTrue);
    expect(saved.single.detectedAs, startsWith('bt_name:MTP-II*@0.4'));
    await disposeApp(t, db);
  });

  testWidgets('Bluetooth off: the section says so in Arabic', (t) async {
    final db = await open(t, paired: const BluetoothScan.problem(BluetoothProblem.off), locale: const Locale('ar'));
    expect(find.byKey(const Key('bt-problem')), findsOneWidget);
    expect(find.textContaining('البلوتوث مغلق'), findsOneWidget);
    expect(find.text('طابعات البلوتوث'), findsOneWidget);
    await disposeApp(t, db);
  });
}
