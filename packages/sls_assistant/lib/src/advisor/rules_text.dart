import 'package:sls_core/sls_core.dart';
import 'package:sls_printing/sls_printing.dart';

import 'suggestion.dart';
import 'text_metrics.dart';

/// Fonts known to contain Arabic glyphs (bundled or common on Windows /
/// Android). Others trigger the fallback warning.
const arabicCapableFonts = {
  'IBM Plex Sans Arabic', 'Noto Sans Arabic', 'Noto Kufi Arabic', 'Noto Naskh Arabic', //
  'Cairo', 'Tajawal', 'Amiri', 'Arial', 'Tahoma', 'Segoe UI', 'Times New Roman', 'Roboto',
};

const double minLatinPt = 5, minArabicPt = 7;

/// Text rules on the merged document (so bound values are measured).
List<Suggestion> textRules(LabelDocument merged) {
  final out = <Suggestion>[];
  final texts = merged.elements.whereType<TextElement>().where((e) => e.visible).toList();
  for (final e in texts) {
    final s = e.style;
    final t = e.text;
    if (t.trim().isEmpty) {
      out.add(Suggestion('text.empty', AdviceLevel.info, elementId: e.id));
      continue;
    }
    final arabic = hasArabic(t);
    final min = arabic ? minArabicPt : minLatinPt;
    if (s.fontSizePt < min) {
      out.add(
        Suggestion(
          'text.too_small',
          AdviceLevel.warning,
          elementId: e.id,
          params: {'pt': s.fontSizePt, 'min': min},
          fix: (d) => replaceElement(
            d,
            e.id,
            (x) => x.withCommon(style: x.style.copyWith(fontSizePt: min)),
          ),
        ),
      );
    }
    final lines = TextMetrics.linesNeeded(t, s, e.frame.width);
    final allowed =
        e.maxLines ?? (e.frame.height / TextMetrics.lineHeightHmm(s)).floor().clamp(1, 1000);
    final tooTall = lines * TextMetrics.lineHeightHmm(s) > e.frame.height * 1.05;
    if (lines > allowed || tooTall) {
      final fit = TextMetrics.fittingSize(t, s, e.frame, e.maxLines);
      out.add(
        Suggestion(
          'text.overflow',
          AdviceLevel.warning,
          elementId: e.id,
          params: {'lines': lines},
          fix: fit == null
              ? null
              : (d) => replaceElement(
                  d,
                  e.id,
                  (x) => x.withCommon(style: x.style.copyWith(fontSizePt: fit)),
                ),
        ),
      );
    }
    if (arabic) {
      final font = s.fontFamily;
      if (font != null && !arabicCapableFonts.contains(font)) {
        out.add(
          Suggestion(
            'text.arabic_font',
            AdviceLevel.warning,
            elementId: e.id,
            params: {'font': font},
            fix: (d) => replaceElement(
              d,
              e.id,
              (x) => x.withCommon(style: x.style.copyWith(fontFamily: () => null)),
            ),
          ),
        );
      }
      if (s.direction == TextDir.ltr) {
        out.add(
          Suggestion(
            'text.arabic_ltr',
            AdviceLevel.warning,
            elementId: e.id,
            fix: (d) => replaceElement(
              d,
              e.id,
              (x) => x.withCommon(style: x.style.copyWith(direction: TextDir.auto)),
            ),
          ),
        );
      }
      out.add(Suggestion('text.raster', AdviceLevel.info, elementId: e.id));
    }
  }
  // Colour / contrast for every visible element.
  final fills = merged.elements
      .where(
        (e) =>
            e.visible &&
            e is RectElement &&
            e.style.fillColor != null &&
            isDarkColor(e.style.fillColor!),
      )
      .toList();
  for (final e in merged.elements.where((e) => e.visible)) {
    final ink = e is RectElement && e.style.fillColor != null
        ? e.style.fillColor!
        : e.style.strokeColor;
    if (e is! ImageElement && !isDarkColor(ink)) {
      out.add(
        Suggestion(
          'color.light',
          AdviceLevel.warning,
          elementId: e.id,
          fix: (d) => replaceElement(
            d,
            e.id,
            (x) => x.withCommon(style: x.style.copyWith(strokeColor: 0xFF000000)),
          ),
        ),
      );
    }
    if (e is TextElement &&
        isDarkColor(e.style.strokeColor) &&
        fills.any((r) => r.id != e.id && r.zIndex <= e.zIndex && _overlap(r.frame, e.frame))) {
      out.add(Suggestion('contrast.dark_on_dark', AdviceLevel.warning, elementId: e.id));
    }
  }
  for (var i = 0; i < texts.length; i++) {
    for (var j = i + 1; j < texts.length; j++) {
      if (_overlap(texts[i].frame, texts[j].frame)) {
        out.add(
          Suggestion(
            'overlap.text',
            AdviceLevel.warning,
            elementId: texts[j].id,
            params: {'other': texts[i].id},
          ),
        );
      }
    }
  }
  return out;
}

bool _overlap(Frame a, Frame b) =>
    a.x < b.x + b.width && b.x < a.x + a.width && a.y < b.y + b.height && b.y < a.y + a.height;
