import 'package:sls_core/sls_core.dart';
import 'package:sls_printing/sls_printing.dart';

String _languageTag(PrinterLanguage l) => switch (l) {
  PrinterLanguage.epl2 => 'EPL2',
  PrinterLanguage.zpl => 'ZPL',
  PrinterLanguage.raster => 'EPL2-GW',
  PrinterLanguage.tspl => 'TSPL',
  PrinterLanguage.escpos => 'ESCPOS',
  PrinterLanguage.cpcl => 'CPCL',
  PrinterLanguage.systemDriver => 'DRIVER',
};

/// Calibration/test label (one per language: the header names the language
/// it was encoded in) sized to [profile]: a millimetre ruler along the
/// top and left edges (1 mm ticks, longer every 5 and 10 mm), a 1 mm inset
/// frame and 5 mm corner boxes to measure offsets, an Arabic sample (bitmap
/// path), a Latin sample (native font), a numeric Code 128 and a QR code.
LabelDocument buildTestLabel(PrinterProfile profile, PrinterInfo printer) {
  final w = profile.widthHmm, h = profile.heightHmm;
  final els = <LabelElement>[];
  var n = 0;
  ElementCommon c(int x, int y, int ew, int eh, {ElementStyle? style}) => ElementCommon(
    id: 'tp${n++}',
    frame: Frame(x: x, y: y, width: ew, height: eh),
    style: style ?? const ElementStyle(strokeWidth: 15),
  );
  // Ruler ticks.
  for (var mm = 0; mm * 100 <= w; mm++) {
    final len = mm % 10 == 0 ? 300 : (mm % 5 == 0 ? 200 : 100);
    els.add(LineElement(c(mm * 100, 0, 0, len)));
  }
  for (var mm = 0; mm * 100 <= h; mm++) {
    final len = mm % 10 == 0 ? 300 : (mm % 5 == 0 ? 200 : 100);
    els.add(LineElement(c(0, mm * 100, len, 0)));
  }
  // 1 mm inset frame and 5 mm corner boxes.
  els.add(RectElement(c(100, 100, w - 200, h - 200)));
  for (final (x, y) in [(400, 400), (w - 900, 400), (400, h - 900), (w - 900, h - 900)]) {
    els.add(RectElement(c(x, y, 500, 500)));
  }
  // Latin line across the top (native resident font), then the Arabic
  // sample and a numeric Code 128 on the left, QR on the right (bitmaps).
  els.add(
    TextElement(
      c(1000, 350, w - 2000, 450, style: const ElementStyle(fontSizePt: 6)),
      text: '${_languageTag(printer.language)} ${printer.dpi}dpi ${w ~/ 100}x${h ~/ 100}mm',
    ),
  );
  final col = (w * 0.62).round();
  final rowH = ((h - 1900) ~/ 2).clamp(450, 1500);
  els.add(
    TextElement(
      c(
        1000,
        900,
        col - 1100,
        rowH,
        style: const ElementStyle(fontSizePt: 9, direction: TextDir.rtl),
      ),
      text: 'اختبار ١٢٣',
    ),
  );
  els.add(
    BarcodeElement(
      c(1000, 900 + rowH + 100, col - 1100, rowH),
      symbology: BarcodeSymbology.code128,
      data: '2844',
      showText: false,
    ),
  );
  final qr = (h - 1900).clamp(600, w - col - 1000);
  els.add(QrElement(c(col, 900, qr, qr), data: 'SLS ${printer.dpi}dpi'));
  return LabelDocument(
    id: 'test-print',
    name: 'Test print',
    canvas: LabelCanvas(width: w, height: h),
    elements: els,
  );
}
