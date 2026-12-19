import 'dart:io';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:sls_printing/sls_printing.dart';
import 'package:sls_transport_android/sls_transport_android.dart';

import 'printer_discovery.dart';

/// Why Bluetooth printers could not be listed.
enum BluetoothProblem { unsupported, off, denied, failed }

/// Bluetooth Classic devices that may be printers, with what was skipped.
class BluetoothScan {
  const BluetoothScan(this.printers, {this.problem, this.bleOnlySkipped = 0, this.detail});
  const BluetoothScan.problem(BluetoothProblem p, [String? detail])
    : this(const [], problem: p, detail: detail);

  final List<FoundPrinter> printers;
  final BluetoothProblem? problem;

  /// BLE-only devices are not supported (no SPP) and are left out.
  final int bleOnlySkipped;
  final String? detail;

  /// Both lists, de-duplicated by MAC address (first wins).
  BluetoothScan merge(BluetoothScan other) {
    final seen = {for (final p in printers) p.address};
    return BluetoothScan(
      [
        ...printers,
        for (final p in other.printers)
          if (seen.add(p.address)) p,
      ],
      problem: other.problem ?? problem,
      bleOnlySkipped: bleOnlySkipped + other.bleOnlySkipped,
      detail: other.detail ?? detail,
    );
  }
}

/// A Bluetooth device as a found printer.
FoundPrinter bluetoothPrinter(String address, {String? name}) => FoundPrinter(
  source: DiscoverySource.bluetooth,
  name: (name == null || name.trim().isEmpty) ? address : name,
  productName: name,
  address: address,
);

/// Paired devices and optional discovery. Overridable in tests.
abstract interface class BluetoothScanner {
  /// False where there is no Bluetooth transport (Windows, tests by default).
  bool get available;
  Future<BluetoothScan> paired();
  Future<BluetoothScan> discover();
}

/// Android: the plugin's Bluetooth Classic SPP methods.
class PlatformBluetoothScanner implements BluetoothScanner {
  const PlatformBluetoothScanner();

  @override
  bool get available => Platform.isAndroid;

  Future<BluetoothScan> _run(Future<List<BluetoothPrinterDevice>> Function() list) async {
    if (!available) return const BluetoothScan([]);
    try {
      final st = await bluetoothState();
      if (!st.supported) return const BluetoothScan.problem(BluetoothProblem.unsupported);
      if (!st.enabled) return const BluetoothScan.problem(BluetoothProblem.off);
      final devices = await list();
      return BluetoothScan([
        for (final d in devices)
          if (!d.bleOnly) bluetoothPrinter(d.address, name: d.name),
      ], bleOnlySkipped: devices.where((d) => d.bleOnly).length);
    } on TransportException catch (e) {
      final denied = e.message.contains('denied') || e.message.contains('no_permission');
      return BluetoothScan.problem(
        denied ? BluetoothProblem.denied : BluetoothProblem.failed,
        e.message,
      );
    } on Object catch (e) {
      return BluetoothScan.problem(BluetoothProblem.failed, '$e');
    }
  }

  @override
  Future<BluetoothScan> paired() => _run(listPairedBluetooth);

  @override
  Future<BluetoothScan> discover() => _run(discoverBluetooth);
}

final bluetoothScannerProvider = Provider<BluetoothScanner>(
  (ref) => const PlatformBluetoothScanner(),
);

/// Paired Bluetooth devices with suggestions. Refresh with `ref.invalidate`.
final pairedBluetoothProvider =
    FutureProvider.autoDispose<(BluetoothScan, List<DiscoveredPrinter>)>((ref) async {
      final scanner = ref.watch(bluetoothScannerProvider);
      if (!scanner.available) return (const BluetoothScan([]), const <DiscoveredPrinter>[]);
      final table = await ref.watch(detectionTableProvider.future);
      final scan = await scanner.paired();
      return (scan, [for (final f in scan.printers) suggest(f, table)]);
    });
