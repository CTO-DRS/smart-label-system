import 'package:sls_core/sls_core.dart';
import 'package:sls_printing/sls_printing.dart';

import 'suggestion.dart';

/// Quiet zones in modules (left, right): GS1 General Specifications for
/// EAN/UPC, ISO/IEC 15417 / 16388 (10X) for Code 128 / Code 39.
(int, int) quietZoneModules(BarcodeSymbology s) => switch (s) {
  BarcodeSymbology.ean13 => (11, 7),
  BarcodeSymbology.ean8 => (7, 7),
  BarcodeSymbology.upca => (9, 9),
  BarcodeSymbology.code128 || BarcodeSymbology.code39 || BarcodeSymbology.gs1128 => (10, 10),
};

/// Recommended minimum module (X) in hmm: GS1 retail minimum 80 % of
/// 0.330 mm for EAN/UPC; 0.25 mm (2 dots at 203 dpi) for Code 128/39 on
/// direct thermal, where 1-dot bars bleed.
int minModuleHmm(BarcodeSymbology s) => switch (s) {
  BarcodeSymbology.ean13 || BarcodeSymbology.ean8 || BarcodeSymbology.upca => 26,
  _ => 25,
};

String _mm(num hmm) => (hmm / 100).toStringAsFixed(2);

/// Bar code and QR rules on the merged document at [dpi]. Bars are assumed
/// left-aligned in the frame, as the native EPL2 `B` command prints them
/// (the bitmap path centres them, which only adds quiet zone).
List<Suggestion> codeRules(LabelDocument merged, int dpi) {
  final out = <Suggestion>[];
  int dotsToHmm(int d) => (d * 2540 / dpi).round();
  for (final e in merged.elements.where((e) => e.visible)) {
    if (e is BarcodeElement) {
      final LinearSymbol sym;
      try {
        sym = encodeLinear(e.symbology, e.data);
      } on SymbolEncodingException {
        out.add(
          Suggestion(
            'barcode.invalid',
            AdviceLevel.error,
            elementId: e.id,
            params: {'reason': barcodeDataError(e.symbology, e.data) ?? 'encode'},
          ),
        );
        continue;
      }
      final module = fitModuleDots(sym.modules, hmmToDots(e.frame.width, dpi));
      final minHmm = minModuleHmm(e.symbology);
      final minDots = (minHmm * dpi / 2540).ceil();
      final needW = sym.modules * minDots;
      final canGrow = needW <= hmmToDots(merged.canvas.width, dpi) - 2 * 8;
      LabelDocument widen(LabelDocument d) => replaceElement(d, e.id, (x) {
        final w = dotsToHmm(needW) + 10;
        final nx = (x.frame.x + w > d.canvas.width - 100) ? (d.canvas.width - w) ~/ 2 : x.frame.x;
        return x.withCommon(
          frame: Frame(x: nx, y: x.frame.y, width: w, height: x.frame.height),
        );
      });
      if (module == 0) {
        out.add(
          Suggestion(
            'barcode.too_dense',
            AdviceLevel.error,
            elementId: e.id,
            params: {'need': _mm(dotsToHmm(sym.modules))},
            fix: canGrow ? widen : null,
          ),
        );
        continue;
      }
      final moduleHmm = dotsToHmm(module);
      if (moduleHmm < minHmm) {
        out.add(
          Suggestion(
            'barcode.module_small',
            AdviceLevel.warning,
            elementId: e.id,
            params: {'mm': _mm(moduleHmm), 'dots': module, 'min': _mm(minHmm)},
            fix: canGrow ? widen : null,
          ),
        );
      }
      final (ql, qr) = quietZoneModules(e.symbology);
      final barsEnd = e.frame.x + dotsToHmm(sym.modules * module);
      final (left, right) = _gaps(merged, e, e.frame.x, barsEnd);
      if (left < ql * moduleHmm) {
        out.add(
          Suggestion(
            'barcode.quiet_zone',
            AdviceLevel.warning,
            elementId: e.id,
            params: {'side': 'left', 'have': _mm(left), 'need': _mm(ql * moduleHmm)},
          ),
        );
      }
      if (right < qr * moduleHmm) {
        out.add(
          Suggestion(
            'barcode.quiet_zone',
            AdviceLevel.warning,
            elementId: e.id,
            params: {'side': 'right', 'have': _mm(right), 'need': _mm(qr * moduleHmm)},
          ),
        );
      }
      final bars = e.showText ? e.frame.height * 3 ~/ 4 : e.frame.height;
      if (bars < 500) {
        out.add(
          Suggestion(
            'barcode.short',
            AdviceLevel.warning,
            elementId: e.id,
            params: {'mm': _mm(bars), 'min': '5.00'},
          ),
        );
      }
    } else if (e is QrElement && e.data.isNotEmpty) {
      final MatrixSymbol sym;
      try {
        sym = encodeQr(e.data, e.errorCorrection);
      } on SymbolEncodingException {
        out.add(Suggestion('qr.too_dense', AdviceLevel.error, elementId: e.id));
        continue;
      }
      final side = e.frame.width < e.frame.height ? e.frame.width : e.frame.height;
      final module = fitModuleDots(sym.size, hmmToDots(side, dpi));
      if (module == 0) {
        out.add(Suggestion('qr.too_dense', AdviceLevel.error, elementId: e.id));
        continue;
      }
      if (module < 3) {
        out.add(
          Suggestion(
            'qr.module_small',
            AdviceLevel.warning,
            elementId: e.id,
            params: {'dots': module},
          ),
        );
      }
      final q = dotsToHmm(4 * module);
      final f = e.frame;
      final c = merged.canvas;
      if (f.x < q || f.y < q || c.width - f.x - side < q || c.height - f.y - side < q) {
        out.add(
          Suggestion('qr.quiet_zone', AdviceLevel.info, elementId: e.id, params: {'need': _mm(q)}),
        );
      }
    }
  }
  return out;
}

/// Free space left of [x0] and right of [x1] to the label edge or the
/// nearest other visible element sharing the bar code's rows.
(int, int) _gaps(LabelDocument d, LabelElement bc, int x0, int x1) {
  var left = x0, right = d.canvas.width - x1;
  final f = bc.frame;
  for (final o in d.elements) {
    if (o.id == bc.id || !o.visible || o is RectElement && o.style.fillColor == null) continue;
    final g = o.frame;
    if (g.y >= f.y + f.height || f.y >= g.y + g.height) continue;
    if (g.x + g.width <= x0) left = left < x0 - (g.x + g.width) ? left : x0 - (g.x + g.width);
    if (g.x >= x1) right = right < g.x - x1 ? right : g.x - x1;
  }
  return (left, right);
}
