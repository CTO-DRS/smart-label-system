import 'dart:convert';
import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:sls_app/data/repositories/preset_repository.dart';
import 'package:sls_app/data/repositories/settings_repository.dart';
import 'package:sls_app/features/printing/application/bluetooth_discovery.dart';
import 'package:sls_app/features/printing/application/printer_discovery.dart';
import 'package:sls_app/features/printing/application/printer_draft.dart';
import 'package:sls_printing/sls_printing.dart';

import '../helpers.dart';
import 'fakes.dart';

Map<String, Object?> asset(String name) =>
    jsonDecode(File('assets/printing/$name').readAsStringSync()) as Map<String, Object?>;

void main() {
  final table = DetectionTable.fromJson(asset('detection.json'));
  final lib = PresetLibrary.fromJson(asset('presets.json'));

  PrinterDraft draftFor(FoundPrinter f) => PrinterDraft.fromDiscovery(suggest(f, table), lib);

  test('TSC driver -> TSPL draft with the TSC preset and 50x25 stock', () {
    final d = draftFor(sampleWindowsPrinters[0]);
    expect(d.language, PrinterLanguage.tspl);
    expect(d.modelPresetId, 'tsc_ttp244pro');
    expect((d.dpi, d.maxWidthDots), (203, 832));
    expect(d.stockPresetId, 's_50x25');
    final s = d.toSetup(id: 'p', profileId: 'pp');
    expect(s.info.transport, TransportKind.winspool);
    expect(s.info.transportParams['printerName'], 'TSC TE200');
    expect(s.detectedAs, 'driver:TSC*@0.85');
    expect(s.isVerified, isFalse);
  });

  test('Brother QL -> system driver at 300 dpi with a 62 mm stock', () {
    final d = draftFor(sampleWindowsPrinters[2]);
    expect(d.language, PrinterLanguage.systemDriver);
    expect((d.modelPresetId, d.dpi), ('brother_ql800', 300));
    expect(d.stockPresetId, 's_dk22205');
    expect(d.media, MediaType.continuous);
  });

  test('unknown printer -> generic system driver; override is recorded', () {
    final d = draftFor(sampleWindowsPrinters[3]);
    expect(d.language, PrinterLanguage.systemDriver);
    expect(d.suggestion.source, 'fallback');
    final z = d.copyWith(language: PrinterLanguage.zpl);
    expect(z.overridden, isTrue);
    expect(z.toSetup(id: 'p', profileId: 'pp').detectedAs, endsWith('(user: zpl)'));
  });

  test('USB and network connections follow the language', () {
    const usb = FoundPrinter(
      source: DiscoverySource.usb,
      name: 'TE200',
      vendorId: 0x1203,
      address: '/dev/bus/usb/001/002',
    );
    final d = draftFor(usb);
    expect(d.language, PrinterLanguage.tspl);
    final c = connectionFor(usb, d.language);
    expect((c.$1, c.$2['usbDevice']), (TransportKind.usb, '/dev/bus/usb/001/002'));
    expect(connectionFor(usb, PrinterLanguage.systemDriver).$1, TransportKind.system);
    final net = networkPrinter('10.0.0.9', port: 6101);
    final n = connectionFor(net, PrinterLanguage.zpl);
    expect((n.$1, n.$2['host'], n.$2['port']), (TransportKind.tcp, '10.0.0.9', '6101'));
  });

  test('Bluetooth: low suggestion from the name, SPP connection by MAC', () {
    final bt = bluetoothPrinter('DC:0D:51:5F:43:3E', name: 'MTP-II');
    final d = draftFor(bt);
    expect(d.language, PrinterLanguage.escpos);
    final c = connectionFor(bt, d.language);
    expect((c.$1, c.$2['btAddress']), (TransportKind.bluetooth, 'DC:0D:51:5F:43:3E'));
    expect(connectionFor(bt, PrinterLanguage.systemDriver).$1, TransportKind.system);
    expect(bluetoothPrinter('AA:BB:CC:DD:EE:FF').name, 'AA:BB:CC:DD:EE:FF');
  });

  test('ESC/POS draft gets a receipt stock that fits the head', () {
    final d = draftFor(
      const FoundPrinter(
        source: DiscoverySource.windows,
        name: 'POS-58',
        driverName: 'POS-58 Printer',
      ),
    );
    expect(d.language, PrinterLanguage.escpos);
    expect(d.maxWidthDots, 384);
    expect(d.stockPresetId, 's_rcpt58');
  });

  test('user label stocks are saved, replaced and deleted in settings', () async {
    final db = memoryDb();
    final repo = PresetRepository(SettingsRepository(db));
    expect(await repo.userStocks(), isEmpty);
    final a = LabelStockPreset(id: 'u1', name: 'Jar', widthHmm: 6000, heightHmm: 6000, user: true);
    await repo.saveStock(a);
    await repo.saveStock(
      LabelStockPreset(id: 'u1', name: 'Jar lid', widthHmm: 6500, heightHmm: 6500, user: true),
    );
    final list = await repo.userStocks();
    expect((list.single.name, list.single.widthHmm, list.single.user), ('Jar lid', 6500, true));
    await repo.deleteStock('u1');
    expect(await repo.userStocks(), isEmpty);
    await db.close();
  });
}
