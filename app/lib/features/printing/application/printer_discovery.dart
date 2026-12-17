import 'dart:convert';
import 'dart:io';

import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:sls_printing/sls_printing.dart';
import 'package:sls_transport_android/sls_transport_android.dart';
import 'package:sls_transport_windows/sls_transport_windows.dart';

import '../../../app/providers.dart';
import '../../../data/repositories/preset_repository.dart';
import 'transport_factory.dart';

/// Where a found printer came from.
enum DiscoverySource { windows, usb, network, bluetooth }

/// What the OS reports about a printer, before any suggestion.
class FoundPrinter {
  const FoundPrinter({
    required this.source,
    required this.name,
    this.driverName,
    this.vendorId,
    this.productName,
    this.address,
  });

  final DiscoverySource source;

  /// Windows queue name, USB product label, Bluetooth name, or `host:port`.
  final String name;
  final String? driverName;
  final int? vendorId;
  final String? productName;

  /// Windows printer name, Android USB device path, Bluetooth MAC, or
  /// `host:port`.
  final String? address;
}

/// A found printer with the detection table's suggestion.
class DiscoveredPrinter {
  const DiscoveredPrinter(this.found, this.suggestion);
  final FoundPrinter found;
  final PrinterSuggestion suggestion;

  /// `source:pattern@confidence`, stored with the printer.
  String get detectedAs =>
      '${suggestion.source}:${suggestion.pattern ?? '-'}@${suggestion.confidence}';
}

/// Lists printers the OS can see. Overridable in tests and screenshots.
abstract interface class PrinterScanner {
  Future<List<FoundPrinter>> scan();
}

/// Windows: installed printers with driver names. Android: USB devices.
class PlatformPrinterScanner implements PrinterScanner {
  const PlatformPrinterScanner();

  @override
  Future<List<FoundPrinter>> scan() async {
    if (Platform.isWindows) {
      return [
        for (final p in listWindowsPrinterDetails())
          FoundPrinter(
            source: DiscoverySource.windows,
            name: p.name,
            driverName: p.driverName,
            address: p.name,
          ),
      ];
    }
    if (Platform.isAndroid) {
      return [
        for (final d in await listUsbPrinters())
          FoundPrinter(
            source: DiscoverySource.usb,
            name: d.label,
            vendorId: d.vendorId,
            productName: d.productName,
            address: d.device,
          ),
      ];
    }
    return const [];
  }
}

/// Suggestion for one found printer.
DiscoveredPrinter suggest(FoundPrinter f, DetectionTable t) =>
    DiscoveredPrinter(f, switch (f.source) {
      DiscoverySource.windows => t.forWindowsPrinter(queueName: f.name, driverName: f.driverName),
      DiscoverySource.usb => t.forUsb(f.vendorId ?? 0, productName: f.productName ?? f.name),
      DiscoverySource.network => t.forNetwork(),
      DiscoverySource.bluetooth => t.forBluetooth(f.productName),
    });

/// A printer entered by address (raw TCP, port 9100 by default).
FoundPrinter networkPrinter(String host, {int port = 9100}) =>
    FoundPrinter(source: DiscoverySource.network, name: '$host:$port', address: '$host:$port');

/// The transport and parameters a discovered printer uses with [language].
(TransportKind, Map<String, String>) connectionFor(FoundPrinter f, PrinterLanguage language) {
  final system = language == PrinterLanguage.systemDriver;
  switch (f.source) {
    case DiscoverySource.windows:
      return (TransportKind.winspool, {TransportParams.printerName: f.address ?? f.name});
    case DiscoverySource.usb:
      return system
          ? (TransportKind.system, const <String, String>{})
          : (TransportKind.usb, {TransportParams.usbDevice: f.address ?? ''});
    case DiscoverySource.bluetooth:
      return system
          ? (TransportKind.system, const <String, String>{})
          : (TransportKind.bluetooth, {TransportParams.btAddress: f.address ?? ''});
    case DiscoverySource.network:
      if (system) return (TransportKind.system, const <String, String>{});
      final parts = (f.address ?? f.name).split(':');
      return (
        TransportKind.tcp,
        {
          TransportParams.host: parts.first,
          TransportParams.port: parts.length > 1 ? parts[1] : '9100',
        },
      );
  }
}

final printerScannerProvider = Provider<PrinterScanner>((ref) => const PlatformPrinterScanner());

/// The detection table asset.
final detectionTableProvider = FutureProvider<DetectionTable>((ref) async {
  final raw = await rootBundle.loadString('assets/printing/detection.json', cache: false);
  return DetectionTable.fromJson(jsonDecode(raw) as Map<String, Object?>);
});

final presetRepositoryProvider = Provider<PresetRepository>(
  (ref) => PresetRepository(ref.watch(settingsRepositoryProvider)),
);

/// Built-in presets plus the user's label stocks.
final presetLibraryProvider = FutureProvider<PresetLibrary>((ref) async {
  final raw = await rootBundle.loadString('assets/printing/presets.json', cache: false);
  final base = PresetLibrary.fromJson(jsonDecode(raw) as Map<String, Object?>);
  return base.withUserStocks(await ref.watch(presetRepositoryProvider).userStocks());
});

/// Scan + suggest. Refresh with `ref.invalidate`.
final discoveredPrintersProvider = FutureProvider.autoDispose<List<DiscoveredPrinter>>((ref) async {
  final table = await ref.watch(detectionTableProvider.future);
  final found = await ref.watch(printerScannerProvider).scan();
  return [for (final f in found) suggest(f, table)];
});
