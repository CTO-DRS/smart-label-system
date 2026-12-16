import 'dart:ffi';
import 'dart:typed_data';

import 'package:ffi/ffi.dart';
import 'package:sls_printing/sls_printing.dart';
import 'package:win32/win32.dart';

/// Sends bytes to an installed Windows printer through the spooler with the
/// `RAW` data type, so the driver (e.g. ZDesigner) passes EPL2 through
/// unchanged. Win32 sequence: OpenPrinter → StartDocPrinter(level 1,
/// pDatatype "RAW") → StartPagePrinter → WritePrinter → EndPagePrinter →
/// EndDocPrinter → ClosePrinter (Microsoft "How to: Send raw data to a printer
/// by using the Win32 API").
///
/// NOT verified against real hardware; see docs/PHASE2_REPORT_AR.md.
class WinspoolTransport implements PrinterTransport {
  WinspoolTransport(this.printerName, {this.documentName = 'Smart Label'}) {
    if (printerName.trim().isEmpty) throw ArgumentError('printerName');
  }

  final String printerName;
  final String documentName;
  PRINTER_HANDLE? _handle;
  bool _docStarted = false;

  @override
  String get describe => 'winspool://$printerName';

  @override
  Future<void> open() async {
    using((arena) {
      final ph = arena<Pointer>();
      final r = OpenPrinter(printerName.toPcwstr(allocator: arena), ph, null);
      if (!r.value) throw TransportException('OpenPrinter("$printerName") failed: ${r.error}');
      final h = PRINTER_HANDLE(ph.value);
      final doc = arena<DOC_INFO_1>();
      doc.ref
        ..pDocName = documentName.toPwstr(allocator: arena)
        ..pOutputFile = PWSTR(nullptr)
        ..pDatatype = 'RAW'.toPwstr(allocator: arena);
      if (StartDocPrinter(h, 1, doc) == 0) {
        ClosePrinter(h);
        throw TransportException('StartDocPrinter(RAW) failed for "$printerName"');
      }
      if (!StartPagePrinter(h)) {
        EndDocPrinter(h);
        ClosePrinter(h);
        throw TransportException('StartPagePrinter failed for "$printerName"');
      }
      _handle = h;
      _docStarted = true;
    });
  }

  @override
  Future<int> write(Uint8List bytes) async {
    final h = _handle;
    if (h == null) throw TransportException('not open');
    return using((arena) {
      final buf = arena<Uint8>(bytes.length);
      buf.asTypedList(bytes.length).setAll(0, bytes);
      final written = arena<Uint32>();
      if (!WritePrinter(h, buf, bytes.length, written)) {
        throw TransportException('WritePrinter failed for "$printerName"');
      }
      if (written.value != bytes.length) {
        throw TransportException('WritePrinter wrote ${written.value} of ${bytes.length} bytes');
      }
      return written.value;
    });
  }

  @override
  Future<void> close() async {
    final h = _handle;
    _handle = null;
    if (h == null) return;
    if (_docStarted) {
      EndPagePrinter(h);
      EndDocPrinter(h);
      _docStarted = false;
    }
    ClosePrinter(h);
  }
}

/// Names of local and connected printers (EnumPrinters level 4).
List<String> listWindowsPrinters() => using((arena) {
  const flags = PRINTER_ENUM_LOCAL | PRINTER_ENUM_CONNECTIONS;
  final needed = arena<Uint32>(), count = arena<Uint32>();
  EnumPrinters(flags, null, 4, null, 0, needed, count);
  if (needed.value == 0) return const <String>[];
  final buf = arena<Uint8>(needed.value);
  final r = EnumPrinters(flags, null, 4, buf, needed.value, needed, count);
  if (!r.value) throw TransportException('EnumPrinters failed: ${r.error}');
  final infos = buf.cast<PRINTER_INFO_4>();
  return [for (var i = 0; i < count.value; i++) infos[i].pPrinterName.toDartString()];
});
