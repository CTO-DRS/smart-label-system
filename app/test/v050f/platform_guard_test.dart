import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:sls_app/features/expiry/expiry_alerts.dart';
import 'package:sls_app/features/printing/application/bluetooth_discovery.dart';
import 'package:sls_app/features/printing/application/transport_factory.dart';
import 'package:sls_app/features/scan/barcode_scanner.dart';
import 'package:sls_printing/sls_printing.dart';

import '../printing/fakes.dart';

/// macOS (and Linux, where tests run) is "desktop without Windows APIs":
/// Windows spooler/serial and the Android-only plugins (USB, Bluetooth,
/// system print framework, OCR, camera scan, notifications) are switched
/// off by the platform guards, so nothing calls a missing plugin.
void main() {
  final otherDesktop = !Platform.isWindows && !Platform.isAndroid;

  test('only TCP printing is offered and the others fail with a clear message', () {
    expect(availableTransports(), [TransportKind.tcp]);
    for (final k in [
      TransportKind.winspool,
      TransportKind.serial,
      TransportKind.usb,
      TransportKind.bluetooth,
    ]) {
      final p = PrinterInfo(
        id: 'p',
        displayName: 'P',
        model: 'm',
        language: PrinterLanguage.epl2,
        transport: k,
        transportParams: const {
          'printerName': 'P',
          'comPort': 'COM1',
          'usbDevice': 'u',
          'btAddress': 'b',
        },
        dpi: 203,
        maxWidthDots: 832,
      );
      expect(() => transportFor(p), throwsA(isA<TransportException>()), reason: '$k');
    }
    expect(() => systemPrinterFor(tcpPrinter().info), throwsA(isA<TransportException>()));
  }, skip: !otherDesktop);

  test('Android-only plugins report unavailable', () async {
    expect(PlatformBluetoothScanner().available, isFalse);
    expect(CameraBarcodeScanner().available, isFalse);
    expect(platformExpiryAlerts(), isA<InAppExpiryAlerts>());
    expect(await discoverPrinters(TransportKind.usb), isEmpty);
    expect(await discoverPrinters(TransportKind.bluetooth), isEmpty);
  }, skip: !otherDesktop);
}
