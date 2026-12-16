import 'dart:ffi';

import 'package:ffi/ffi.dart';
import 'package:sls_printing/sls_printing.dart';
import 'package:win32/win32.dart';

// win32 6.4 has no bindings for the GDI print-job calls; these follow the
// Win32 signatures (wingdi.h): int StartDocW(HDC, const DOCINFOW*),
// int StartPage(HDC), int EndPage(HDC), int EndDoc(HDC), int AbortDoc(HDC).
// Top-level finals are lazy, so gdi32.dll is only opened on Windows.
final _gdi = DynamicLibrary.open('gdi32.dll');
final _startDoc = _gdi
    .lookupFunction<
      Int32 Function(Pointer, Pointer<DOCINFOW>),
      int Function(Pointer, Pointer<DOCINFOW>)
    >('StartDocW');
typedef _HdcFn = Int32 Function(Pointer);
typedef _HdcDart = int Function(Pointer);
final _startPage = _gdi.lookupFunction<_HdcFn, _HdcDart>('StartPage');
final _endPage = _gdi.lookupFunction<_HdcFn, _HdcDart>('EndPage');
final _endDoc = _gdi.lookupFunction<_HdcFn, _HdcDart>('EndDoc');
final _abortDoc = _gdi.lookupFunction<_HdcFn, _HdcDart>('AbortDoc');

/// `DOCINFOW` (wingdi.h).
final class DOCINFOW extends Struct {
  @Int32()
  external int cbSize;
  external Pointer<Utf16> lpszDocName;
  external Pointer<Utf16> lpszOutput;
  external Pointer<Utf16> lpszDatatype;
  @Uint32()
  external int fwType;
}

/// System-driver output on Windows: draws each rendered label through the
/// printer's own driver with GDI, so any installed printer works, whatever
/// its command language.
///
/// Sequence (Microsoft "Printing" docs): OpenPrinter + DocumentProperties to
/// set a custom paper size equal to the label (dmPaperWidth/dmPaperLength in
/// 0.1 mm) → CreateDC with that DEVMODE → StartDoc → per page StartPage,
/// StretchDIBits of the 1-bit label scaled to the label size at the driver's
/// LOGPIXELSX/Y (shifted by PHYSICALOFFSETX/Y so the label's top-left is the
/// paper's top-left) → EndPage → EndDoc → DeleteDC.
///
/// [outputFile] sends the job to a file (DOCINFO lpszOutput), used by the
/// CI test with "Microsoft Print to PDF". NOT verified on a label printer.
class GdiLabelPrinter implements SystemLabelPrinter {
  GdiLabelPrinter(this.printerName, {this.outputFile}) {
    if (printerName.trim().isEmpty) throw ArgumentError('printerName');
  }

  final String printerName;
  final String? outputFile;

  @override
  String get describe => 'gdi://$printerName';

  @override
  Future<void> printPages(List<SystemPrintPage> pages, {String jobName = 'Smart Label'}) async {
    if (pages.isEmpty) throw ArgumentError('no pages');
    using((arena) {
      final first = pages.first;
      final dm = _devMode(arena, first.widthHmm, first.heightHmm);
      final hdc = CreateDC(null, arena.pcwstr(printerName), null, dm);
      if (hdc.address == 0) throw TransportException('CreateDC("$printerName") failed');
      try {
        final doc = arena<DOCINFOW>();
        doc.ref
          ..cbSize = sizeOf<DOCINFOW>()
          ..lpszDocName = jobName.toNativeUtf16(allocator: arena)
          ..lpszOutput = outputFile == null ? nullptr : outputFile!.toNativeUtf16(allocator: arena)
          ..lpszDatatype = nullptr
          ..fwType = 0;
        if (_startDoc(hdc, doc) <= 0) {
          throw TransportException('StartDoc failed for "$printerName"');
        }
        try {
          for (final p in pages) {
            for (var c = 0; c < p.copies; c++) {
              _page(arena, hdc, p);
            }
          }
        } on Object {
          _abortDoc(hdc);
          rethrow;
        }
        if (_endDoc(hdc) <= 0) throw TransportException('EndDoc failed for "$printerName"');
      } finally {
        DeleteDC(hdc);
      }
    });
  }

  /// The printer's default DEVMODE with the paper set to the label size, or
  /// null when the driver refuses (CreateDC then uses its defaults).
  Pointer<DEVMODE>? _devMode(Arena arena, int widthHmm, int heightHmm) {
    final ph = arena<Pointer>();
    final name = arena.pcwstr(printerName);
    if (!OpenPrinter(name, ph, null).value) {
      throw TransportException('OpenPrinter("$printerName") failed');
    }
    final h = PRINTER_HANDLE(ph.value);
    try {
      final size = DocumentProperties(null, h, name, null, null, 0);
      if (size <= 0) return null;
      final dm = arena<Uint8>(size).cast<DEVMODE>();
      if (DocumentProperties(null, h, name, dm, null, DM_OUT_BUFFER) < 0) return null;
      dm.ref
        ..dmFields = dm.ref.dmFields | DM_PAPERWIDTH | DM_PAPERLENGTH | DM_ORIENTATION
        ..dmPaperSize = 0
        ..dmPaperWidth = (widthHmm / 10).round()
        ..dmPaperLength = (heightHmm / 10).round()
        ..dmOrientation = 1; // DMORIENT_PORTRAIT
      if (DocumentProperties(null, h, name, dm, dm, DM_IN_BUFFER | DM_OUT_BUFFER) < 0) {
        return null;
      }
      return dm;
    } finally {
      ClosePrinter(h);
    }
  }

  static void _page(Arena arena, HDC hdc, SystemPrintPage p) {
    if (_startPage(hdc) <= 0) throw TransportException('StartPage failed');
    final dpiX = GetDeviceCaps(hdc, LOGPIXELSX), dpiY = GetDeviceCaps(hdc, LOGPIXELSY);
    final offX = GetDeviceCaps(hdc, PHYSICALOFFSETX), offY = GetDeviceCaps(hdc, PHYSICALOFFSETY);
    final destW = (p.widthHmm * dpiX / 2540).round(), destH = (p.heightHmm * dpiY / 2540).round();
    final bmp = p.bitmap;
    // 1-bit top-down DIB: rows padded to 4 bytes, colour 0 white, 1 black.
    final stride = ((bmp.width + 31) >> 5) << 2;
    final bits = arena<Uint8>(stride * bmp.height);
    final view = bits.asTypedList(stride * bmp.height);
    for (var y = 0; y < bmp.height; y++) {
      view.setRange(y * stride, y * stride + bmp.bytesPerRow, bmp.bits, y * bmp.bytesPerRow);
    }
    final info = arena<Uint8>(sizeOf<BITMAPINFOHEADER>() + 8);
    final h = info.cast<BITMAPINFOHEADER>().ref
      ..biSize = sizeOf<BITMAPINFOHEADER>()
      ..biWidth = bmp.width
      ..biHeight = -bmp.height
      ..biPlanes = 1
      ..biBitCount = 1
      ..biCompression =
          0 // BI_RGB
      ..biSizeImage = stride * bmp.height
      ..biClrUsed = 2
      ..biClrImportant = 2;
    assert(h.biBitCount == 1);
    info.asTypedList(sizeOf<BITMAPINFOHEADER>() + 8).setRange(
      sizeOf<BITMAPINFOHEADER>(),
      sizeOf<BITMAPINFOHEADER>() + 8,
      const [0xFF, 0xFF, 0xFF, 0, 0, 0, 0, 0],
    );
    final lines = StretchDIBits(
      hdc,
      -offX,
      -offY,
      destW,
      destH,
      0,
      0,
      bmp.width,
      bmp.height,
      bits,
      info.cast<BITMAPINFO>(),
      DIB_RGB_COLORS,
      SRCCOPY,
    );
    if (lines == 0) throw TransportException('StretchDIBits failed');
    if (_endPage(hdc) <= 0) throw TransportException('EndPage failed');
  }
}

/// An installed printer with its driver and port (EnumPrinters level 2).
class WindowsPrinterDetails {
  const WindowsPrinterDetails(this.name, this.driverName, this.portName);
  final String name, driverName, portName;
}

/// Local and connected printers with driver names, used by detection.
List<WindowsPrinterDetails> listWindowsPrinterDetails() => using((arena) {
  const flags = PRINTER_ENUM_LOCAL | PRINTER_ENUM_CONNECTIONS;
  final needed = arena<Uint32>(), count = arena<Uint32>();
  EnumPrinters(flags, null, 2, null, 0, needed, count);
  if (needed.value == 0) return const <WindowsPrinterDetails>[];
  final buf = arena<Uint8>(needed.value);
  final r = EnumPrinters(flags, null, 2, buf, needed.value, needed, count);
  if (!r.value) throw TransportException('EnumPrinters(2) failed: ${r.error}');
  final infos = buf.cast<PRINTER_INFO_2>();
  String s(PWSTR p) => p.address == 0 ? '' : p.toDartString();
  return [
    for (var i = 0; i < count.value; i++)
      WindowsPrinterDetails(
        s(infos[i].pPrinterName),
        s(infos[i].pDriverName),
        s(infos[i].pPortName),
      ),
  ];
});
