import 'package:sls_core/sls_core.dart';

import 'suggestion.dart';

/// Rough, renderer-free text metrics used to warn about overflow. Average
/// advance widths (em): Latin 0.55, digits 0.56, Arabic 0.48 (joined
/// letters), spaces 0.28; bold +8 %. Line height 1.25 em. These are
/// estimates; the final check is the 1-bit print preview.
abstract final class TextMetrics {
  static double advanceEm(int rune) {
    if (rune == 0x20) return 0.28;
    if (rune >= 0x30 && rune <= 0x39) return 0.56;
    if (rune >= 0x0660 && rune <= 0x0669) return 0.5;
    if ((rune >= 0x064B && rune <= 0x065F) || rune == 0x0670) return 0; // tashkeel
    if (rune >= 0x0600 && rune <= 0x06FF) return 0.48;
    if (rune >= 0x41 && rune <= 0x5A) return 0.66; // capitals
    return 0.55;
  }

  /// Width of one line in hmm.
  static double lineWidthHmm(String line, ElementStyle s) {
    final em = line.runes.fold(0.0, (a, r) => a + advanceEm(r));
    return em * s.fontSizePt * hmmPerPt * (s.bold ? 1.08 : 1);
  }

  static double lineHeightHmm(ElementStyle s) => s.fontSizePt * hmmPerPt * 1.25;

  /// Lines needed when wrapping words into [widthHmm] (explicit `\n` kept).
  static int linesNeeded(String text, ElementStyle s, int widthHmm) {
    var lines = 0;
    for (final para in text.split('\n')) {
      var cur = 0.0;
      var n = 1;
      for (final w in para.split(' ')) {
        final ww = lineWidthHmm(w, s);
        final sp = cur == 0 ? 0 : lineWidthHmm(' ', s);
        if (cur > 0 && cur + sp + ww > widthHmm) {
          n++;
          cur = ww;
        } else {
          cur += sp + ww;
        }
      }
      lines += n;
    }
    return lines;
  }

  /// Largest font size (pt, 0.5 steps, ≥ [minPt]) at which [text] fits
  /// [frame] in [maxLines] (null = as many as fit); `null` if none.
  static double? fittingSize(
    String text,
    ElementStyle s,
    Frame frame,
    int? maxLines, {
    double minPt = 4,
  }) {
    for (var pt = s.fontSizePt; pt >= minPt; pt -= 0.5) {
      final st = s.copyWith(fontSizePt: pt);
      final n = linesNeeded(text, st, frame.width);
      final allowed = maxLines ?? (frame.height / lineHeightHmm(st)).floor().clamp(1, 1000);
      if (n <= allowed && n * lineHeightHmm(st) <= frame.height * 1.05) return pt;
    }
    return null;
  }
}
