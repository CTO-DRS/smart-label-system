import 'package:sls_core/sls_core.dart';

/// Small helper that lays elements out in *relative* coordinates (0..1 of
/// the canvas) so one template definition scales to several label sizes.
/// All output is still integer hmm.
class RelativeLayout {
  RelativeLayout(this.width, this.height, {this.margin = 150});

  final int width;
  final int height;

  /// Inner margin in hmm (default 1.5 mm).
  final int margin;
  final List<LabelElement> _els = [];
  int _n = 0;

  int get innerW => width - 2 * margin;
  int get innerH => height - 2 * margin;

  Frame frame(double x, double y, double w, double h) => Frame(
    x: margin + (innerW * x).round(),
    y: margin + (innerH * y).round(),
    width: (innerW * w).round().clamp(1, 1 << 30),
    height: (innerH * h).round().clamp(1, 1 << 30),
  );

  /// Font size (pt) that fills about 75% of a single-line box of height [h].
  static double fontFor(int hHmm) {
    final pt = hHmm / 100 * 0.75 / 0.3528;
    return pt.clamp(4, 120).roundToDouble();
  }

  /// Largest whole font size (pt, at least 4) at which [sample] fits on one
  /// line of a box [wHmm] wide, so a fixed-length code (GTIN-14, a date)
  /// is never cut with «…». Uses a conservative 0.62 em per character
  /// (digits and Latin capitals of the bundled fonts are about 0.55-0.6 em).
  static double fitWidthPt(String sample, int wHmm) {
    if (sample.isEmpty) return 120;
    final pt = (wHmm / 100) / (sample.length * 0.62 * 0.3528);
    return pt.floorToDouble().clamp(4, 120);
  }

  ElementCommon _c(Frame f, {DataBinding? binding, ElementStyle? style, String? name}) =>
      ElementCommon(
        id: 'e${++_n}',
        frame: f,
        zIndex: _n,
        binding: binding,
        style: style ?? ElementStyle.defaults,
        name: name,
      );

  void text(
    double x,
    double y,
    double w,
    double h,
    String sample, {
    String? field,
    String? format,
    bool bold = false,
    TextAlignment align = TextAlignment.start,
    double scale = 1,
    TextDir dir = TextDir.auto,
    bool fit = false,
  }) {
    final f = frame(x, y, w, h);
    var pt = (fontFor(f.height) * scale).clamp(4, 120).roundToDouble();
    if (fit) pt = pt.clamp(4, fitWidthPt(sample, f.width)).toDouble();
    _els.add(
      TextElement(
        _c(
          f,
          binding: field == null ? null : DataBinding(field: field, format: format),
          style: ElementStyle(
            fontSizePt: pt,
            bold: bold,
            align: align,
            direction: dir,
          ),
          name: field,
        ),
        text: sample,
        maxLines: 1,
      ),
    );
  }

  void barcode(
    double x,
    double y,
    double w,
    double h, {
    BarcodeSymbology symbology = BarcodeSymbology.ean13,
    String sample = '6281007031233',
    String? field = 'barcode',
    bool showText = true,
  }) => _els.add(
    BarcodeElement(
      _c(
        frame(x, y, w, h),
        binding: field == null ? null : DataBinding(field: field),
        name: field,
      ),
      symbology: symbology,
      data: sample,
      showText: showText,
    ),
  );

  void qr(
    double x,
    double y,
    double size, {
    String sample = 'https://example.com',
    String? field,
    MatrixSymbology symbology = MatrixSymbology.qr,
  }) {
    final f = frame(x, y, size, size);
    final side = f.width < f.height ? f.width : f.height;
    _els.add(
      QrElement(
        _c(
          Frame(x: f.x, y: f.y, width: side, height: side),
          binding: field == null ? null : DataBinding(field: field),
          name: field,
        ),
        data: sample,
        symbology: symbology,
      ),
    );
  }

  void hLine(double y, {int stroke = 25}) => _els.add(
    LineElement(
      _c(
        Frame(x: margin, y: margin + (innerH * y).round(), width: innerW, height: 0),
        style: ElementStyle(strokeWidth: stroke),
      ),
    ),
  );

  void border({int radius = 150, int stroke = 25}) => _els.add(
    RectElement(
      _c(
        Frame(x: margin ~/ 2, y: margin ~/ 2, width: width - margin, height: height - margin),
        style: ElementStyle(strokeWidth: stroke),
      ),
      cornerRadius: radius,
    ),
  );

  void box(double x, double y, double w, double h, {bool filled = false}) => _els.add(
    RectElement(_c(frame(x, y, w, h), style: ElementStyle(fillColor: filled ? 0xFF000000 : null))),
  );

  List<LabelElement> build() => List.unmodifiable(_els);
}
