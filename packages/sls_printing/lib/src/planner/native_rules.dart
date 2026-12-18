import 'package:sls_core/sls_core.dart';

import '../barcode/symbols.dart';
import '../epl2/epl2_types.dart';
import '../field_sanitizer.dart';
import 'geometry.dart';
import 'plan.dart';

/// Either a native item or the reason it must be a bitmap.
typedef NativeResult = ({PlanItem? item, String reason});

NativeResult _no(String reason) => (item: null, reason: reason);
NativeResult _yes(PlanItem item, String reason) => (item: item, reason: reason);

/// Element → native command, or why not. Rules (EPL Programming Guide
/// 14245L-003): resident fonts are single-byte code page 437 (p.31) so only
/// printable ASCII is native; QR is "only offered with Japanese Character
/// bar code printer configurations" (p.34) so QR is always a bitmap; images,
/// ellipses, rounded or rotated shapes have no native command.
NativeResult nativeFor(LabelElement e, int dpi, int dx, int dy) {
  if (!e.visible) return _no('hidden');
  if (e.frame.rotation != 0) return _no('rotated');
  final f = e.frame;
  final x = hmmToDots(f.x, dpi) + dx, y = hmmToDots(f.y, dpi) + dy;
  final w = hmmToDots(f.width, dpi), h = hmmToDots(f.height, dpi);
  if (x < 0 || y < 0) return _no('negative_position');
  return switch (e) {
    TextElement() => _text(e, x, y, w, h, dpi),
    BarcodeElement() => _barcode(e, x, y, w, h),
    RectElement() => _rect(e, x, y, w, h, dpi),
    LineElement() => _line(e, x, y, w, h, dpi),
    QrElement() => _matrix(e, x, y, w, h),
    ImageElement() => _no('image'),
    EllipseElement() => _no('ellipse'),
  };
}

NativeResult _text(TextElement e, int x, int y, int w, int h, int dpi) {
  final s = e.style;
  final text = e.text;
  if (text.isEmpty) return _no('empty');
  if (text.contains('\n')) return _no('multiline');
  if (!isPrintableAscii(text)) return _no('non_ascii');
  if (s.direction == TextDir.rtl) return _no('rtl');
  if (s.fontFamily != null) return _no('custom_font');
  if (s.bold || s.italic) return _no('font_style');
  if (!isDarkColor(s.strokeColor) || s.fillColor != null) return _no('color');
  final fit = fitEpl2Font(text, s.fontSizePt, dpi);
  if (fit == null) return _no('font_size');
  final (font, mul) = fit;
  final tw = text.length * font.cellWidth(dpi) * mul;
  final th = font.cellHeight(dpi) * mul;
  if (tw > w + 1) return _no('too_wide');
  final tx = switch (s.align) {
    TextAlignment.start => x,
    TextAlignment.center => x + (w - tw) ~/ 2,
    TextAlignment.end => x + w - tw,
  };
  final ty = y + (h > th ? (h - th) ~/ 2 : 0);
  return _yes(NativeText(tx, ty, text, font, mul), 'ascii_text');
}

/// Picks the resident font and uniform multiplier whose cell height is
/// closest to [pt] points at [dpi]; null when the best is more than 25 % off.
/// Font 5 is upper case only (p.45).
(Epl2Font, int)? fitEpl2Font(String text, double pt, int dpi) {
  final target = pt * dpi / 72;
  final hasLower = text.toUpperCase() != text;
  (Epl2Font, int)? best;
  var bestErr = double.infinity;
  for (final f in Epl2Font.values) {
    if (f == Epl2Font.f5 && hasLower) continue;
    for (final m in epl2HorizontalMultipliers) {
      final err = (f.cellHeight(dpi) * m - target).abs();
      if (err < bestErr) {
        bestErr = err;
        best = (f, m);
      }
    }
  }
  return bestErr <= target * 0.25 ? best : null;
}

/// EPL2 bar code type for each symbology (Table 1, p.53).
Epl2Barcode epl2BarcodeFor(BarcodeSymbology s) => switch (s) {
  BarcodeSymbology.code128 => Epl2Barcode.code128Auto,
  BarcodeSymbology.code39 => Epl2Barcode.code39,
  BarcodeSymbology.ean13 => Epl2Barcode.ean13,
  BarcodeSymbology.ean8 => Epl2Barcode.ean8,
  BarcodeSymbology.upca => Epl2Barcode.upcA,
  // Only for its narrow-bar limits: EPL2 GS1-128 stays a bitmap (the
  // planner checks LanguageCapabilities.nativeGs1).
  BarcodeSymbology.gs1128 => Epl2Barcode.ucc128,
};

/// GS1 DataMatrix as a printer command where the language has one (ZPL
/// `^BX` quality 200, TSPL `DMATRIX`; EPL2 has no Data Matrix command and
/// QR stays a bitmap). Square sizes up to 48 modules so the forced
/// rows/columns fit ZPL's 9–49 range; modules of at least 2 dots.
NativeResult _matrix(QrElement e, int x, int y, int w, int h) {
  if (e.symbology != MatrixSymbology.gs1DataMatrix) return _no('qr_not_native');
  if (!isDarkColor(e.style.strokeColor)) return _no('color');
  final MatrixSymbol sym;
  try {
    sym = encodeGs1DataMatrix(e.data);
  } on SymbolEncodingException {
    return _no('invalid_data');
  }
  if (sym.size > 48) return _no('matrix_too_large_for_native');
  final module = (w < h ? w : h) ~/ sym.size;
  if (module < 2) return _no('too_dense_for_native');
  return _yes(
    NativeMatrix(x, y, data: e.data, moduleDots: module.clamp(2, 40), size: sym.size),
    'gs1_datamatrix',
  );
}

NativeResult _barcode(BarcodeElement e, int x, int y, int w, int h) {
  if (!isDarkColor(e.style.strokeColor)) return _no('color');
  final LinearSymbol sym;
  try {
    sym = encodeLinear(e.symbology, e.data);
  } on SymbolEncodingException {
    return _no('invalid_data');
  }
  // GS1-128: the printers' own interpretation line is not verified to show
  // the AI parentheses, so with "show text" on it is drawn as a bitmap.
  if (e.symbology == BarcodeSymbology.gs1128 && e.showText) return _no('gs1_text_bitmap');
  final type = epl2BarcodeFor(e.symbology);
  var module = fitModuleDots(sym.modules, w);
  if (module < type.minNarrow) return _no('too_dense_for_native');
  if (module > type.maxNarrow) module = type.maxNarrow;
  final barsH = e.showText ? (h * 3) ~/ 4 : h;
  if (barsH < 8) return _no('too_short');
  final gtinPayload = switch (e.symbology) {
    BarcodeSymbology.ean13 => 12,
    BarcodeSymbology.ean8 => 7,
    BarcodeSymbology.upca => 11,
    _ => null,
  };
  final data = gtinPayload == null ? e.data : e.data.substring(0, gtinPayload);
  return _yes(
    NativeBarcode(
      x,
      y,
      symbology: e.symbology,
      data: data,
      moduleDots: module,
      heightDots: barsH,
      humanReadable: e.showText,
    ),
    'linear_barcode',
  );
}

NativeResult _rect(RectElement e, int x, int y, int w, int h, int dpi) {
  if (e.cornerRadius != 0) return _no('rounded');
  final s = e.style;
  final t = hmmToDots(s.strokeWidth, dpi);
  final fill = s.fillColor;
  if (fill != null) {
    if (!isDarkColor(fill)) return _no('color');
    return _yes(NativeFill(x, y, w, h), 'filled_rect');
  }
  if (t < 1 || !isDarkColor(s.strokeColor)) return _no('color');
  if (w < 1 || h < 1) return _no('degenerate');
  return _yes(NativeBox(x, y, w, h, t), 'rect');
}

NativeResult _line(LineElement e, int x, int y, int w, int h, int dpi) {
  final s = e.style;
  if (!isDarkColor(s.strokeColor)) return _no('color');
  final t = hmmToDots(s.strokeWidth, dpi);
  if (t < 1) return _no('hairline');
  if (h == 0 && w > 0) return _yes(NativeFill(x, (y - t ~/ 2).clamp(0, 99999), w, t), 'h_line');
  if (w == 0 && h > 0) return _yes(NativeFill((x - t ~/ 2).clamp(0, 99999), y, t, h), 'v_line');
  return _no('diagonal_line');
}

/// Dots a native command will blacken, as rectangles (used by the overlap
/// rule). Bar code height adds a margin for the human-readable line, whose
/// size the printer chooses.
List<DotRect> itemRects(PlanItem item, int dpi) => switch (item) {
  NativeText(:final x, :final y, :final text, :final font, :final multiplier) => [
    (
      x: x,
      y: y,
      w: text.length * font.cellWidth(dpi) * multiplier,
      h: font.cellHeight(dpi) * multiplier,
    ),
  ],
  NativeBarcode(:final x, :final y, :final symbology, :final data, :final moduleDots) => [
    (
      x: x,
      y: y,
      w: encodeLinear(symbology, data).modules * moduleDots,
      h: item.heightDots + (item.humanReadable ? dpi ~/ 6 : 0),
    ),
  ],
  NativeMatrix(:final x, :final y, :final size, :final moduleDots) => [
    (x: x, y: y, w: size * moduleDots, h: size * moduleDots),
  ],
  NativeFill(:final x, :final y, :final width, :final height) => [
    (x: x, y: y, w: width, h: height),
  ],
  NativeBox(:final x, :final y, :final width, :final height, :final thickness) => [
    (x: x, y: y, w: width, h: thickness),
    (x: x, y: y + height - thickness, w: width, h: thickness),
    (x: x, y: y, w: thickness, h: height),
    (x: x + width - thickness, y: y, w: thickness, h: height),
  ],
  RasterBlock(:final x, :final y, :final bitmap) => [
    (x: x, y: y, w: bitmap.width, h: bitmap.height),
  ],
};
