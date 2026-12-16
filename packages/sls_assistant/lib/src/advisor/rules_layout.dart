import 'package:sls_core/sls_core.dart';
import 'package:sls_printing/sls_printing.dart';

import 'suggestion.dart';

String _mm(num hmm) => (hmm / 100).toStringAsFixed(1);

/// Label size sanity against the printer, and elements near/outside edges.
List<Suggestion> layoutRules(LabelDocument doc, PrinterInfo printer, {int safeHmm = 100}) {
  final out = <Suggestion>[];
  final c = doc.canvas;
  if (c.width > printer.maxWidthHmm) {
    out.add(
      Suggestion('label.too_wide', AdviceLevel.error, params: {'max': _mm(printer.maxWidthHmm)}),
    );
  }
  final need = MemoryEstimate.packedBytes(
    hmmToDots(c.width, printer.dpi).clamp(0, printer.maxWidthDots),
    hmmToDots(c.height, printer.dpi),
  );
  if (need > printer.imageMemoryBytes) {
    out.add(
      Suggestion(
        'label.memory',
        AdviceLevel.error,
        params: {'need': need ~/ 1024, 'have': printer.imageMemoryBytes ~/ 1024},
      ),
    );
  }
  if (c.width < 1000 || c.height < 1000) {
    out.add(
      Suggestion(
        'label.tiny',
        AdviceLevel.warning,
        params: {'w': _mm(c.width), 'h': _mm(c.height)},
      ),
    );
  }
  if (c.height > 27900) {
    out.add(Suggestion('label.huge', AdviceLevel.warning, params: {'h': _mm(c.height)}));
  }
  for (final e in doc.elements.where((e) => e.visible)) {
    final f = e.frame;
    final outside = f.x < 0 || f.y < 0 || f.x + f.width > c.width || f.y + f.height > c.height;
    if (outside) {
      out.add(
        Suggestion(
          'element.outside',
          AdviceLevel.error,
          elementId: e.id,
          fix: (d) => fitIntoSafeArea(d, ids: {e.id}, marginHmm: safeHmm),
        ),
      );
      continue;
    }
    final near =
        f.x < safeHmm ||
        f.y < safeHmm ||
        c.width - (f.x + f.width) < safeHmm ||
        c.height - (f.y + f.height) < safeHmm;
    // Full-bleed lines/borders are intentional; only content is checked.
    if (near && e is! RectElement && e is! LineElement) {
      out.add(
        Suggestion(
          'element.near_edge',
          AdviceLevel.info,
          elementId: e.id,
          params: {'mm': _mm(safeHmm)},
          fix: (d) => fitIntoSafeArea(d, ids: {e.id}, marginHmm: safeHmm),
        ),
      );
    }
  }
  return out;
}

/// Auto layout fit: moves (and, if needed, shrinks) elements so they sit
/// inside the label with [marginHmm] on every side. Aspect ratio is kept
/// for QR codes; text font sizes are scaled with the frame.
LabelDocument fitIntoSafeArea(LabelDocument doc, {Set<String>? ids, int marginHmm = 100}) {
  final c = doc.canvas;
  final maxW = c.width - 2 * marginHmm, maxH = c.height - 2 * marginHmm;
  if (maxW <= 0 || maxH <= 0) return doc;
  return doc.copyWith(
    elements: [
      for (final e in doc.elements)
        if ((ids != null && !ids.contains(e.id)) || e.locked) e else _fit(e, marginHmm, maxW, maxH),
    ],
  );
}

LabelElement _fit(LabelElement e, int m, int maxW, int maxH) {
  final f = e.frame;
  var w = f.width, h = f.height;
  var scale = 1.0;
  if (w > maxW || h > maxH) {
    scale = [maxW / (w == 0 ? 1 : w), maxH / (h == 0 ? 1 : h)].reduce((a, b) => a < b ? a : b);
    if (e is! LineElement && e is! TextElement && e is! BarcodeElement) {
      w = (w * scale).floor();
      h = (h * scale).floor();
    } else {
      w = w.clamp(0, maxW);
      h = h.clamp(0, maxH);
    }
  }
  final x = f.x.clamp(m, m + maxW - w);
  final y = f.y.clamp(m, m + maxH - h);
  var out = e.withCommon(
    frame: Frame(x: x, y: y, width: w, height: h, rotation: f.rotation),
  );
  if (out is TextElement && scale < 1) {
    out = out.withCommon(
      style: out.style.copyWith(
        fontSizePt: (out.style.fontSizePt * scale).clamp(4, 200).floorToDouble(),
      ),
    );
  }
  return out;
}
