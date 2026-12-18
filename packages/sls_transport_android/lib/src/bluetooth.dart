/// Bluetooth Classic SPP (RFCOMM) printer transport for Android.
///
/// The Kotlin side (`BluetoothSpp.kt`) opens an RFCOMM socket to the Serial
/// Port Profile UUID `00001101-0000-1000-8000-00805F9B34FB` and writes the job
/// in chunks. BLE-only printers are not supported (ADR 0014).
library;

import 'package:flutter/services.dart';
import 'package:sls_printing/sls_printing.dart';

import 'channel.dart';

/// Radio type Android reports for a device (`BluetoothDevice.getType`).
enum BluetoothDeviceType { classic, le, dual, unknown }

/// A paired or discovered Bluetooth device.
class BluetoothPrinterDevice {
  const BluetoothPrinterDevice({
    required this.address,
    this.name,
    this.type = BluetoothDeviceType.unknown,
    this.majorClass = 0,
    this.bonded = false,
  });

  factory BluetoothPrinterDevice.fromMap(Map<Object?, Object?> m) => BluetoothPrinterDevice(
    address: m['address']! as String,
    name: m['name'] as String?,
    type: BluetoothDeviceType.values.asNameMap()[m['type']] ?? BluetoothDeviceType.unknown,
    majorClass: (m['majorClass'] as int?) ?? 0,
    bonded: m['bonded'] == true,
  );

  /// MAC address, e.g. `DC:0D:51:5F:43:3E`.
  final String address;
  final String? name;
  final BluetoothDeviceType type;

  /// `BluetoothClass.Device.Major` (0x0600 = imaging, which includes printers).
  final int majorClass;
  final bool bonded;

  /// Major device class "imaging" (Bluetooth Assigned Numbers, Class of Device).
  static const majorImaging = 0x0600;

  /// BLE-only devices have no RFCOMM/SPP and cannot be used.
  bool get bleOnly => type == BluetoothDeviceType.le;

  String get label => (name == null || name!.trim().isEmpty) ? address : name!;
}

/// Adapter state and granted permissions.
class BluetoothState {
  const BluetoothState({
    required this.supported,
    required this.enabled,
    required this.connectGranted,
    required this.scanGranted,
  });

  factory BluetoothState.fromMap(Map<Object?, Object?> m) => BluetoothState(
    supported: m['supported'] == true,
    enabled: m['enabled'] == true,
    connectGranted: m['connectGranted'] == true,
    scanGranted: m['scanGranted'] == true,
  );

  final bool supported, enabled, connectGranted, scanGranted;
}

/// Write failures carry the bytes already sent in `details`, which the print
/// queue uses to decide whether a chunk may be resent.
TransportException _bt(PlatformException e) => TransportException(
  'Bluetooth ${e.code}: ${e.message}',
  bytesSent: e.details is int && (e.details as int) >= 0 ? e.details as int : null,
);

/// Adapter state (no permission prompt).
Future<BluetoothState> bluetoothState() async {
  final m = await slsTransportChannel.invokeMapMethod<Object?, Object?>('btState');
  return BluetoothState.fromMap(m ?? const {});
}

/// Asks for the runtime permissions: BLUETOOTH_CONNECT on Android 12+, plus
/// BLUETOOTH_SCAN (12+) or ACCESS_FINE_LOCATION (8–11) when [scan] is true.
Future<bool> requestBluetoothPermissions({bool scan = false}) async {
  try {
    return await slsTransportChannel.invokeMethod<bool>('btRequestPermissions', {'scan': scan}) ??
        false;
  } on PlatformException catch (e) {
    throw _bt(e);
  }
}

List<BluetoothPrinterDevice> _devices(List<Object?>? raw) => [
  for (final m in raw ?? const <Object?>[]) BluetoothPrinterDevice.fromMap(m! as Map<Object?, Object?>),
];

/// Devices paired in Android settings (asks for permission first).
Future<List<BluetoothPrinterDevice>> listPairedBluetooth() async {
  try {
    if (!await requestBluetoothPermissions()) {
      throw TransportException('Bluetooth permission denied');
    }
    return _devices(await slsTransportChannel.invokeListMethod<Object?>('btPaired'));
  } on PlatformException catch (e) {
    throw _bt(e);
  }
}

/// Classic discovery for [timeout] (asks for scan permission first). Found
/// devices must still be paired in Android settings before most printers
/// accept a connection.
Future<List<BluetoothPrinterDevice>> discoverBluetooth({
  Duration timeout = const Duration(seconds: 12),
}) async {
  try {
    if (!await requestBluetoothPermissions(scan: true)) {
      throw TransportException('Bluetooth scan permission denied');
    }
    return _devices(
      await slsTransportChannel.invokeListMethod<Object?>('btDiscover', {
        'timeoutMs': timeout.inMilliseconds,
      }),
    );
  } on PlatformException catch (e) {
    throw _bt(e);
  }
}

/// Writes a job to one SPP printer.
///
/// [chunkSize] bytes are written at a time with [chunkDelay] between chunks,
/// so small printer buffers are not overrun (both are conservative defaults,
/// not measured on a printer). A stale connection is reconnected once, but
/// only when nothing has been sent yet: resending part of a job could print
/// garbage or twice.
class AndroidBluetoothTransport implements PrinterTransport {
  AndroidBluetoothTransport(
    this.address, {
    this.timeout = const Duration(seconds: 10),
    this.chunkSize = 512,
    this.chunkDelay = const Duration(milliseconds: 10),
  });

  final String address;
  final Duration timeout, chunkDelay;
  final int chunkSize;

  @override
  String get describe => 'bt://$address';

  Future<void> _connect() async {
    try {
      await slsTransportChannel.invokeMethod<bool>('btConnect', {
        'address': address,
        'timeoutMs': timeout.inMilliseconds,
      });
    } on PlatformException catch (e) {
      throw _bt(e);
    }
  }

  @override
  Future<void> open() async {
    try {
      if (!await requestBluetoothPermissions()) {
        throw TransportException('Bluetooth permission denied');
      }
    } on PlatformException catch (e) {
      throw _bt(e);
    }
    await _connect();
  }

  Future<int> _write(Uint8List bytes) async =>
      await slsTransportChannel.invokeMethod<int>('btWrite', {
        'address': address,
        'bytes': bytes,
        'chunk': chunkSize,
        'chunkDelayMs': chunkDelay.inMilliseconds,
        'timeoutMs': timeout.inMilliseconds,
      }) ??
      0;

  @override
  Future<int> write(Uint8List bytes) async {
    try {
      return await _write(bytes);
    } on PlatformException catch (e) {
      final sent = e.details is int ? e.details as int : -1;
      final retry = sent == 0 && (e.code == 'not_connected' || e.code == 'write_failed');
      if (!retry) throw _bt(e);
    }
    await _connect();
    try {
      return await _write(bytes);
    } on PlatformException catch (e) {
      throw _bt(e);
    }
  }

  @override
  Future<void> close() async {
    try {
      await slsTransportChannel.invokeMethod<void>('btClose', {'address': address});
    } on PlatformException {
      // Closing an already closed socket is not an error.
    }
  }
}
