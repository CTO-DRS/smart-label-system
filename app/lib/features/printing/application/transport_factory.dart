import 'dart:io';

import 'package:sls_printing/sls_printing.dart';
import 'package:sls_transport_android/sls_transport_android.dart';
import 'package:sls_transport_windows/sls_transport_windows.dart';

import 'system_print_pdf.dart';

/// Keys used in `PrinterInfo.transportParams`.
abstract final class TransportParams {
  static const printerName = 'printerName'; // winspool
  static const host = 'host'; // tcp
  static const port = 'port'; // tcp
  static const comPort = 'comPort'; // serial
  static const baud = 'baud'; // serial
  static const usbDevice = 'usbDevice'; // Android USB
  static const btAddress = 'btAddress'; // Android Bluetooth SPP (MAC)
}

/// Which transports exist on this OS.
List<TransportKind> availableTransports() => [
  if (Platform.isWindows) ...[TransportKind.winspool, TransportKind.serial],
  if (Platform.isAndroid) ...[TransportKind.usb, TransportKind.bluetooth, TransportKind.system],
  TransportKind.tcp,
];

/// Builds the transport for a configured printer, or throws a
/// [TransportException] that says what is missing.
PrinterTransport transportFor(PrinterInfo p) {
  String need(String k) {
    final v = p.transportParams[k];
    if (v == null || v.trim().isEmpty) {
      throw TransportException('missing "$k" for ${p.displayName}');
    }
    return v;
  }

  switch (p.transport) {
    case TransportKind.tcp:
      return TcpTransport(
        need(TransportParams.host),
        port: int.tryParse(p.transportParams[TransportParams.port] ?? '') ?? 9100,
      );
    case TransportKind.winspool:
      if (!Platform.isWindows) {
        throw TransportException('Windows spooler is only available on Windows');
      }
      return WinspoolTransport(need(TransportParams.printerName));
    case TransportKind.serial:
      if (!Platform.isWindows) {
        throw TransportException('Serial ports are supported on Windows only');
      }
      return SerialTransport(
        need(TransportParams.comPort),
        settings: SerialSettings(
          baud: int.tryParse(p.transportParams[TransportParams.baud] ?? '') ?? 9600,
        ),
      );
    case TransportKind.usb:
      if (!Platform.isAndroid) {
        throw TransportException('USB host printing is implemented for Android only');
      }
      return AndroidUsbTransport(need(TransportParams.usbDevice));
    case TransportKind.bluetooth:
      if (!Platform.isAndroid) {
        throw TransportException('Bluetooth printing is implemented for Android only');
      }
      return AndroidBluetoothTransport(need(TransportParams.btAddress));
    case TransportKind.system:
      throw TransportException('${p.displayName} prints through the system driver, not raw bytes');
  }
}

/// The OS print path for a system-driver printer: GDI through the named
/// Windows printer, or the Android print framework.
SystemLabelPrinter systemPrinterFor(PrinterInfo p) {
  if (Platform.isWindows) {
    final name = p.transportParams[TransportParams.printerName];
    if (name == null || name.trim().isEmpty) {
      throw TransportException('missing "${TransportParams.printerName}" for ${p.displayName}');
    }
    return GdiLabelPrinter(name);
  }
  if (Platform.isAndroid) return const AndroidSystemPrinter();
  throw TransportException('System driver printing is available on Windows and Android');
}

/// Printers the OS can list for [kind] as (value to store, label):
/// Windows spooler queues, Android USB devices or paired Bluetooth devices
/// (BLE-only ones skipped). Empty for the others.
Future<List<(String, String)>> discoverPrinters(TransportKind kind) async {
  if (kind == TransportKind.winspool && Platform.isWindows) {
    return [for (final n in listWindowsPrinters()) (n, n)];
  }
  if (kind == TransportKind.usb && Platform.isAndroid) {
    return [for (final d in await listUsbPrinters()) (d.device, d.label)];
  }
  if (kind == TransportKind.bluetooth && Platform.isAndroid) {
    return [
      for (final d in await listPairedBluetooth())
        if (!d.bleOnly) (d.address, '${d.label} (${d.address})'),
    ];
  }
  return const [];
}
