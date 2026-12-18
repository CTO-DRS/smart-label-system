import 'dart:typed_data';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_riverpod/misc.dart' show Override;
import 'package:flutter_test/flutter_test.dart';
import 'package:sls_app/app/app.dart';
import 'package:sls_app/app/providers.dart';
import 'package:sls_app/data/repositories/settings_repository.dart';
import 'package:sls_app/features/lan/application/lan_client_service.dart';
import 'package:sls_app/features/lan/application/lan_job_printer.dart';
import 'package:sls_app/features/lan/application/lan_providers.dart';
import 'package:sls_app/features/scan/barcode_scanner.dart';
import 'package:sls_app/shared/secure/secret_store.dart';
import 'package:sls_lan/sls_lan.dart';
import 'package:sls_printing/sls_printing.dart';

import '../helpers.dart';
import '../printing/fakes.dart' show tcpPrinter;
import '../smart/smart_test_utils.dart';
import '../widgets/harness.dart';
import 'v040_utils.dart';

const phone = Size(412, 915);
const qr = '192.168.1.20:8787:042113';

/// Stands in for the network: remembers the PIN tried and the jobs sent.
class FakeLanClient extends LanClient {
  FakeLanClient(super.host, super.port);
  static final jobs = <LanJob>[];
  static String? pinTried;
  @override
  Future<({String deviceId, String secret})> pair(String pin, {String device = ''}) async {
    pinTried = pin;
    if (pin != '042113') throw const LanException(LanError.badPin);
    hostName = 'حاسوب المحل';
    deviceId = 'dev1';
    secret = 'sekret';
    return (deviceId: 'dev1', secret: 'sekret');
  }

  @override
  Future<List<LanPrinter>> printers() async => const [
    LanPrinter(id: 'p1', name: 'Xprinter XP-365B', dpi: 203, maxWidthDots: 832, isDefault: true),
    LanPrinter(id: 'p2', name: 'HP LaserJet (Windows)', dpi: 300, maxWidthDots: 2400),
  ];

  @override
  Future<void> send(LanJob job) async => jobs.add(job);
}

final secrets = MemorySecretStore();

List<Override> clientOverrides(String? scan) => [
  secretStoreProvider.overrideWithValue(secrets),
  lanClientSupportedProvider.overrideWithValue(true),
  barcodeScannerProvider.overrideWithValue(FakeScanner(scan)),
  lanClientFactoryProvider.overrideWithValue(FakeLanClient.new),
  lanRendererProvider.overrideWithValue((doc, p) async => MonoBitmap(400, 240)),
];

List<Override> hostOverrides() => [
  secretStoreProvider.overrideWithValue(secrets),
  lanHostSupportedProvider.overrideWithValue(true),
  lanBindProvider.overrideWithValue((host, port) async {}),
  lanAddressesProvider.overrideWithValue(() async => ['192.168.1.20']),
];

void main() {
  setUp(() {
    FakeLanClient.jobs.clear();
    FakeLanClient.pinTried = null;
    secrets.values.clear();
  });

  testWidgets('phone: scan the PC QR, pick its printer, send the rendered label', (t) async {
    final db = memoryDb();
    await seedDesign(t, db, productDoc());
    await pumpApp(t, db: db, size: phone, overrides: clientOverrides(qr));
    go(t, '/print/d1');
    await settle(t);
    await tapKey(t, 'lan-print');
    expect(find.text('اطبع عبر الحاسوب'), findsWidgets);
    await tapKey(t, 'lan-scan');
    expect(FakeLanClient.pinTried, '042113');
    expect(find.text('متصل بـ حاسوب المحل'), findsOneWidget);
    expect(find.byKey(const Key('lan-printer-p2')), findsOneWidget);
    await tapKey(t, 'lan-send');
    final job = FakeLanClient.jobs.single;
    expect(
      [job.printerId, job.copies, job.dpi, job.widthHmm, job.widthDots],
      ['p1', 1, 203, 5000, 400],
    );
    expect(find.byKey(const Key('lan-done')), findsOneWidget);
    final saved = await t.runAsync(() => SavedLanHost.load(settingsOf(t), secrets));
    expect((saved?.deviceId, saved?.secret), ('dev1', 'sekret'));
    expect(secrets.values[SavedLanHost.secretKey], 'sekret', reason: 'secret in the key store');
    final row = await t.runAsync(() => settingsOf(t).read(SavedLanHost.key));
    expect('$row', isNot(contains('sekret')), reason: 'never in the database');
    await disposeApp(t, db);
  });

  testWidgets('phone: typed address with a wrong PIN shows the Arabic error', (t) async {
    final db = memoryDb();
    await seedDesign(t, db, productDoc());
    await pumpApp(t, db: db, size: phone, overrides: clientOverrides(null));
    go(t, '/lan-print/d1');
    await settle(t);
    await t.enterText(find.byKey(const Key('lan-ip')), '192.168.1.20');
    await t.enterText(find.byKey(const Key('lan-pin')), '111111');
    await tapKey(t, 'lan-connect');
    expect(find.text('الرمز السري غير صحيح.'), findsOneWidget);
    await t.enterText(find.byKey(const Key('lan-ip')), '8.8.8.8');
    await tapKey(t, 'lan-connect');
    expect(find.textContaining('عنوان شبكة محلية'), findsOneWidget);
    await disposeApp(t, db);
  });

  testWidgets('phone: a QR that is not a host code is refused', (t) async {
    final db = memoryDb();
    await seedDesign(t, db, productDoc());
    await pumpApp(t, db: db, size: phone, overrides: clientOverrides(milkCode));
    go(t, '/lan-print/d1');
    await settle(t);
    await tapKey(t, 'lan-scan');
    expect(find.text('هذا الرمز ليس رمز مضيف طباعة.'), findsOneWidget);
    expect(FakeLanClient.pinTried, isNull);
    await disposeApp(t, db);
  });

  testWidgets('PC: print host is off by default; on shows PIN, QR and the job log', (t) async {
    final db = await pumpApp(t, overrides: hostOverrides());
    go(t, '/settings');
    await settle(t);
    await t.ensureVisible(find.byKey(const Key('lan-host-switch')));
    await settle(t);
    expect(t.widget<SwitchListTile>(find.byKey(const Key('lan-host-switch'))).value, isFalse);
    expect(find.byKey(const Key('lan-host-qr')), findsNothing);
    await tapKey(t, 'lan-host-switch');
    expect(find.byKey(const Key('lan-host-qr')), findsOneWidget);
    final c = ProviderScope.containerOf(t.element(find.byType(SlsApp)));
    final s = c.read(lanHostControllerProvider);
    expect(isValidPin(s.pin), isTrue);
    expect(PairingPayload.tryParse(s.payload!)?.pin, s.pin);
    c
        .read(lanHostControllerProvider.notifier)
        .host!
        .record(
          LanJobRecord(
            at: DateTime(2026, 12, 17, 20, 5),
            device: 'Android',
            printerName: 'XP-365B',
            name: 'ملصق رف',
            copies: 3,
          ),
        );
    await settle(t);
    expect(find.textContaining('ملصق رف · XP-365B × 3'), findsOneWidget);
    await tapKey(t, 'lan-host-switch');
    expect(find.byKey(const Key('lan-host-qr')), findsNothing);
    await disposeApp(t, db);
  });

  testWidgets('elsewhere the LAN features are hidden', (t) async {
    final db = memoryDb();
    await seedDesign(t, db, productDoc());
    await pumpApp(t, db: db, size: phone);
    go(t, '/print/d1');
    await settle(t);
    expect(find.byKey(const Key('lan-print')), findsNothing);
    go(t, '/settings');
    await settle(t);
    expect(find.byKey(const Key('lan-host-switch')), findsNothing);
    await disposeApp(t, db);
  });

  test('host prints the received bitmap as one full-raster block', () async {
    final setup = tcpPrinter();
    final w = hmmToDots(5000, setup.info.dpi), h = hmmToDots(3000, setup.info.dpi);
    final bits = Uint8List(LanJob.bytesFor(w, h))..[0] = 0xff;
    final job = LanJob(
      printerId: 'p1',
      copies: 2,
      dpi: setup.info.dpi,
      widthHmm: 5000,
      heightHmm: 3000,
      widthDots: w,
      heightDots: h,
      bits: bits,
    );
    final plan = await LanJobPrinter.planReceived(job, setup);
    final block = plan.items.whereType<RasterBlock>().single;
    expect(block.bitmap.getPixel(0, 0), isTrue);
    expect(block.bitmap.getPixel(8, 0), isFalse);
    expect(plan.decisions.single.reason, 'full_raster');
  });
}

SettingsRepository settingsOf(WidgetTester t) =>
    ProviderScope.containerOf(t.element(find.byType(SlsApp))).read(settingsRepositoryProvider);
