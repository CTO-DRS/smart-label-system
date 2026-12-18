/// Android USB host printer transport.
library;

import 'package:flutter/services.dart';
import 'package:sls_printing/sls_printing.dart';

import 'channel.dart';

/// A USB device that looks like a printer (printer class 7 or Zebra VID).
class UsbPrinterDevice {
  const UsbPrinterDevice({
    required this.device,
    required this.vendorId,
    required this.productId,
    this.productName,
    this.manufacturer,
    required this.printerClass,
    required this.hasPermission,
  });

  factory UsbPrinterDevice.fromMap(Map<Object?, Object?> m) => UsbPrinterDevice(
    device: m['device']! as String,
    vendorId: m['vendorId']! as int,
    productId: m['productId']! as int,
    productName: m['productName'] as String?,
    manufacturer: m['manufacturer'] as String?,
    printerClass: m['printerClass'] == true,
    hasPermission: m['hasPermission'] == true,
  );

  /// Android device path, e.g. `/dev/bus/usb/001/002`.
  final String device;
  final int vendorId, productId;
  final String? productName, manufacturer;
  final bool printerClass, hasPermission;

  static const zebraVendorId = 0x0A5F;
  bool get isZebra => vendorId == zebraVendorId;

  String get label =>
      productName ??
      '${isZebra ? 'Zebra' : 'USB'} ${vendorId.toRadixString(16)}:${productId.toRadixString(16)}';
}



/// USB devices that may be printers.
Future<List<UsbPrinterDevice>> listUsbPrinters() async {
  final raw = await slsTransportChannel.invokeListMethod<Object?>('list') ?? const [];
  return [for (final m in raw) UsbPrinterDevice.fromMap(m! as Map<Object?, Object?>)];
}

/// Shows the system USB permission dialog; true when granted.
Future<bool> requestUsbPermission(String device) async =>
    await slsTransportChannel.invokeMethod<bool>('requestPermission', {'device': device}) ?? false;

/// Bulk OUT writer for one USB printer.
class AndroidUsbTransport implements PrinterTransport {
  AndroidUsbTransport(this.device, {this.timeout = const Duration(seconds: 10)});

  final String device;
  final Duration timeout;

  @override
  String get describe => 'usb://$device';

  @override
  Future<void> open() async {
    try {
      if (!await requestUsbPermission(device)) {
        throw TransportException('USB permission denied for $device');
      }
    } on PlatformException catch (e) {
      throw TransportException('USB ${e.code}: ${e.message}');
    }
  }

  @override
  Future<int> write(Uint8List bytes) async {
    try {
      final n = await slsTransportChannel.invokeMethod<int>('write', {
        'device': device,
        'bytes': bytes,
        'timeoutMs': timeout.inMilliseconds,
      });
      return n ?? 0;
    } on PlatformException catch (e) {
      // The plugin reports the bytes already sent in `details`.
      final sent = e.details is int && (e.details as int) >= 0 ? e.details as int : null;
      throw TransportException('USB ${e.code}: ${e.message}', bytesSent: sent);
    }
  }

  @override
  Future<void> close() async {}
}
