import 'dart:typed_data';

import 'package:sls_app/data/repositories/printer_repository.dart';
import 'package:sls_app/features/printing/application/printer_discovery.dart';
import 'package:sls_core/sls_core.dart';
import 'package:sls_printing/sls_printing.dart';

/// Records what would have gone to the printer.
class MemoryTransport implements PrinterTransport {
  MemoryTransport({this.fail = false});
  final bool fail;
  final sent = <Uint8List>[];
  var opened = 0, closed = 0;

  @override
  String get describe => 'memory://';

  @override
  Future<void> open() async {
    opened++;
    if (fail) throw TransportException('printer offline');
  }

  @override
  Future<int> write(Uint8List bytes) async {
    sent.add(bytes);
    return bytes.length;
  }

  @override
  Future<void> close() async => closed++;
}

/// Pure rasterizer for non-widget tests: fills element bounds.
class BoxRasterizer implements LabelRasterizer {
  @override
  Future<MonoBitmap> rasterize(LabelDocument d, {required int dpi, Set<String>? only}) async {
    final bmp = MonoBitmap(hmmToDots(d.canvas.width, dpi), hmmToDots(d.canvas.height, dpi));
    for (final e in d.elements) {
      if (only != null && !only.contains(e.id)) continue;
      final r = frameBounds(e.frame, dpi);
      bmp.fillRect(r.x, r.y, r.w, r.h);
    }
    return bmp;
  }
}

PrinterSetup tcpPrinter({String id = 'p1', bool isDefault = true}) => PrinterSetup(
  PrinterInfo(
    id: id,
    displayName: 'Zebra TLP 2844',
    model: 'TLP 2844',
    language: PrinterLanguage.epl2,
    transport: TransportKind.tcp,
    transportParams: const {'host': '192.168.1.50', 'port': '9100'},
    dpi: 203,
    maxWidthDots: 832,
  ),
  PrinterProfile(id: 'pr-$id', printerId: id, name: '50x25', widthHmm: 5000, heightHmm: 2500),
  isDefault: isDefault,
);

/// Records pages the system driver would print.
class FakeSystemPrinter implements SystemLabelPrinter {
  final printed = <List<SystemPrintPage>>[];

  @override
  String get describe => 'fake-system://';

  @override
  Future<void> printPages(List<SystemPrintPage> pages, {String jobName = 'Smart Label'}) async =>
      printed.add(pages);
}

/// [tcpPrinter] with another language (and the matching transport).
PrinterSetup printerIn(PrinterLanguage language, {String id = 'p1', bool verified = false}) {
  final base = tcpPrinter(id: id);
  final system = language == PrinterLanguage.systemDriver;
  return PrinterSetup(
    PrinterInfo(
      id: id,
      displayName: language.name,
      model: language.name,
      language: language,
      transport: system ? TransportKind.system : TransportKind.tcp,
      transportParams: system ? const {} : base.info.transportParams,
      dpi: 203,
      maxWidthDots: 832,
    ),
    base.profile,
    isDefault: true,
    verifiedAt: verified ? DateTime(2026, 12, 16) : null,
  );
}

/// Scanner returning a fixed list (no OS calls).
class FakeScanner implements PrinterScanner {
  const FakeScanner(this.found);
  final List<FoundPrinter> found;

  @override
  Future<List<FoundPrinter>> scan() async => found;
}

/// Printers a Windows PC might list, for wizard tests and screenshots.
const sampleWindowsPrinters = [
  FoundPrinter(
    source: DiscoverySource.windows,
    name: 'TSC TE200',
    driverName: 'TSC TE200',
    address: 'TSC TE200',
  ),
  FoundPrinter(
    source: DiscoverySource.windows,
    name: 'ZDesigner GK420d',
    driverName: 'ZDesigner GK420d',
    address: 'ZDesigner GK420d',
  ),
  FoundPrinter(
    source: DiscoverySource.windows,
    name: 'Brother QL-800',
    driverName: 'Brother QL-800',
    address: 'Brother QL-800',
  ),
  FoundPrinter(
    source: DiscoverySource.windows,
    name: 'Office printer',
    driverName: 'HP LaserJet Pro M404',
    address: 'Office printer',
  ),
];
