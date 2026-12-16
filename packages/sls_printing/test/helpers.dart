import 'package:sls_core/sls_core.dart';
import 'package:sls_printing/sls_printing.dart';

PrinterInfo tlp(int dpi) => PrinterInfo(
  id: 'p1',
  displayName: 'Zebra TLP 2844',
  model: 'TLP 2844',
  language: PrinterLanguage.epl2,
  transport: TransportKind.usb,
  dpi: dpi,
  maxWidthDots: 832,
);

PrinterProfile media({int w = 5000, int h = 2500, int dx = 0, int dy = 0}) => PrinterProfile(
  id: 'pp',
  printerId: 'p1',
  name: 'label',
  widthHmm: w,
  heightHmm: h,
  offsetXDots: dx,
  offsetYDots: dy,
);

ElementCommon c(String id, int x, int y, int w, int h, {ElementStyle? style, double rot = 0}) =>
    ElementCommon(
      id: id,
      frame: Frame(x: x, y: y, width: w, height: h, rotation: rot),
      style: style ?? ElementStyle.defaults,
    );

LabelDocument docOf(List<LabelElement> els, {int w = 5000, int h = 2500}) => LabelDocument(
  id: 'd',
  name: 'n',
  canvas: LabelCanvas(width: w, height: h),
  elements: els,
);

/// Test rasterizer: fills each requested element's frame bounds black.
class BoxRasterizer implements LabelRasterizer {
  int calls = 0;
  Set<String>? lastOnly;

  @override
  Future<MonoBitmap> rasterize(LabelDocument d, {required int dpi, Set<String>? only}) async {
    calls++;
    lastOnly = only;
    final bmp = MonoBitmap(hmmToDots(d.canvas.width, dpi), hmmToDots(d.canvas.height, dpi));
    for (final e in d.elements) {
      if (only != null && !only.contains(e.id)) continue;
      final r = frameBounds(e.frame, dpi);
      bmp.fillRect(r.x, r.y, r.w, r.h);
    }
    return bmp;
  }
}

/// A printer of [language] with the TLP-like defaults above.
PrinterInfo printerFor(PrinterLanguage language, {int dpi = 203, int maxWidthDots = 832}) =>
    PrinterInfo(
      id: 'p1',
      displayName: language.name,
      model: language.name,
      language: language,
      transport: TransportKind.tcp,
      dpi: dpi,
      maxWidthDots: maxWidthDots,
    );
