import 'dart:io';

import 'package:sls_printing/sls_printing.dart';
import 'package:sls_transport_android/sls_transport_android.dart';
import 'package:sls_transport_windows/sls_transport_windows.dart';

/// Keys used in `PrinterInfo.transportParams`.
abstract final class TransportParams {
  static const printerName = 'printerName'; // winspool
  static const host = 'host'; // tcp
  static const port = 'port'; // tcp
  static const comPort = 'comPort'; // serial
  static const baud = 'baud'; // serial
  static const usbDevice = 'usbDevice'; // Android USB
}

/// Which transports exist on this OS.
List<TransportKind> availableTransports() => [
  if (Platform.isWindows) ...[TransportKind.winspool, TransportKind.serial],
  if (Platform.isAndroid) TransportKind.usb,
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
  }
}

/// Printers the OS can list for [kind] as (value to store, label):
/// Windows spooler queues, or Android USB devices. Empty for the others.
Future<List<(String, String)>> discoverPrinters(TransportKind kind) async {
  if (kind == TransportKind.winspool && Platform.isWindows) {
    return [for (final n in listWindowsPrinters()) (n, n)];
  }
  if (kind == TransportKind.usb && Platform.isAndroid) {
    return [for (final d in await listUsbPrinters()) (d.device, d.label)];
  }
  return const [];
}
