import 'dart:math';

import 'package:meta/meta.dart';
import 'package:sls_core/sls_core.dart';
import 'package:sls_printing/sls_printing.dart';

import '../advisor/rules_codes.dart';
import '../advisor/text_metrics.dart';

/// Scores of one layout variant, each 0..1.
@immutable
class VariantScore {
  const VariantScore({
    required this.hierarchy,
    required this.fit,
    required this.legibility,
    this.issues = const [],
  });

  /// The primary line (price or name) is clearly the largest.
  final double hierarchy;

  /// Every text fits its box and every code fits its width.
  final double fit;

  /// Fonts and bar modules are above the printable minimum at the DPI.
  final double legibility;

  /// Machine codes: `text.overflow`, `font.small`, `barcode.narrow`,
  /// `barcode.short`, `barcode.invalid`, `qr.small`.
  final List<String> issues;

  /// 0..100, weighted: fit 35 %, legibility 35 %, hierarchy 30 %.
  int get total => ((fit * 0.35 + legibility * 0.35 + hierarchy * 0.3) * 100).round();
}

/// Smallest font (pt) we accept: 16 printer dots of cap-to-descender height
/// (≈ 5.7 pt at 203 dpi), never below 5 pt.
double minFontPt(int dpi) => max(5.0, (16 * 72 / dpi * 2).ceil() / 2);

int _dots(num hmm, int dpi) => (hmm * dpi / 2540).floor();

/// Shrinks (and if needed wraps to two lines) a text until it fits its box.
/// Returns the element and whether it fits at ≥ [minPt].
(TextElement, bool) autoFitText(TextElement e, double minPt) {
  final f1 = TextMetrics.fittingSize(e.text, e.style, e.frame, 1, minPt: minPt);
  if (f1 != null) {
    return (e.withCommon(style: e.style.copyWith(fontSizePt: f1)) as TextElement, true);
  }
  if (e.text.contains(' ')) {
    final f2 = TextMetrics.fittingSize(e.text, e.style, e.frame, 2, minPt: minPt);
    if (f2 != null) {
      final w = e.withCommon(style: e.style.copyWith(fontSizePt: f2)) as TextElement;
      return (w.copyWith(maxLines: () => 2), true);
    }
  }
  return (e.withCommon(style: e.style.copyWith(fontSizePt: minPt)) as TextElement, false);
}

/// Scores [doc] at [dpi]. [primaryId] is the element that should lead.
VariantScore scoreLayout(
  LabelDocument doc,
  int dpi, {
  String? primaryId,
  Set<String> overflow = const {},
}) {
  final minPt = minFontPt(dpi);
  final fits = <double>[], legs = <double>[], issues = <String>[];
  final texts = doc.elements.whereType<TextElement>().toList();
  for (final t in texts) {
    final ok = !overflow.contains(t.id);
    fits.add(ok ? 1 : 0);
    if (!ok) issues.add('text.overflow');
    final r = t.style.fontSizePt / minPt;
    legs.add(r < 1 ? 0 : 0.5 + 0.5 * ((r - 1) / 0.8).clamp(0, 1));
    if (r < 1) issues.add('font.small');
  }
  for (final b in doc.elements.whereType<BarcodeElement>()) {
    try {
      final sym = encodeLinear(b.symbology, b.data);
      final (ql, qr) = quietZoneModules(b.symbology);
      final total = sym.modules + ql + qr;
      final need = total * minModuleHmm(b.symbology);
      fits.add(min(1, b.frame.width / need));
      final dots = _dots(b.frame.width / total, dpi);
      legs.add(dots >= 3 ? 1 : (dots == 2 ? 0.8 : 0));
      if (dots < 2 || b.frame.width < need) issues.add('barcode.narrow');
      final hMm = b.frame.height / 100;
      legs.add(min(1, hMm / 8));
      if (hMm < 5) issues.add('barcode.short');
    } on SymbolEncodingException {
      fits.add(0);
      legs.add(0);
      issues.add('barcode.invalid');
    }
  }
  for (final q in doc.elements.whereType<QrElement>()) {
    final side = min(q.frame.width, q.frame.height);
    final n = _matrixSize(q) + 8;
    final dots = _dots(side / n, dpi);
    fits.add(1);
    legs.add(min(1, side / 1200) * (dots >= 2 ? 1 : 0.4));
    if (side < 1000 || dots < 2) issues.add('qr.small');
  }
  double avg(List<double> v) => v.isEmpty ? 1 : v.reduce((a, b) => a + b) / v.length;
  final legibility = legs.isEmpty ? 1.0 : (legs.reduce(min) + avg(legs)) / 2;
  var hierarchy = 1.0;
  final primary = texts.where((t) => t.id == primaryId).firstOrNull;
  if (primary == null) {
    hierarchy = texts.length > 1 ? 0.7 : 1;
  } else if (texts.length > 1) {
    final others = texts.where((t) => t != primary).map((t) => t.style.fontSizePt).reduce(max);
    hierarchy = ((primary.style.fontSizePt / others - 1) / 0.4).clamp(0, 1).toDouble();
  }
  return VariantScore(
    hierarchy: hierarchy,
    fit: avg(fits),
    legibility: legibility,
    issues: List.unmodifiable(issues.toSet()),
  );
}

/// Modules per side, 21 (smallest QR) when the data cannot be encoded yet.
int _matrixSize(QrElement q) {
  try {
    return encodeMatrix(q).size;
  } on SymbolEncodingException {
    return 21;
  }
}
