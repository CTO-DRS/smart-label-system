import 'package:sls_core/sls_core.dart';
import 'package:sls_layout/sls_layout.dart';
import 'package:sls_printing/sls_printing.dart';

import 'rules_codes.dart';
import 'rules_layout.dart';
import 'rules_text.dart';
import 'suggestion.dart';

/// Offline, rule-based design review ("the assistant"): label size sanity,
/// safe margins and auto-fit, text overflow / size / Arabic font fallback,
/// thermal contrast, bar code module width and quiet zones at the printer's
/// dpi, QR module size. Bound values are measured after merging [record]
/// (or a generated sample record), so overflow reflects real data.
abstract final class DesignAdvisor {
  /// A Zebra TLP 2844 at 203 dpi, 104 mm head, 256 KB image memory.
  static final PrinterInfo defaultPrinter = PrinterInfo(
    id: 'advisor',
    displayName: 'TLP 2844',
    model: 'TLP 2844',
    language: PrinterLanguage.epl2,
    transport: TransportKind.usb,
    dpi: 203,
    maxWidthDots: 832,
  );

  static List<Suggestion> review(
    LabelDocument doc, {
    PrinterInfo? printer,
    Map<String, Object?>? record,
    DateTime? now,
  }) {
    final p = printer ?? defaultPrinter;
    final rec = record ?? SampleData.recordFor(doc);
    final merged = MergeEngine.merge(doc, rec, context: MergeContext(now: now ?? DateTime.now()));
    final out = <Suggestion>[
      ...layoutRules(doc, p),
      for (final i in merged.issues)
        if (i.code == 'field.missing')
          Suggestion(
            'binding.sample_missing',
            AdviceLevel.warning,
            elementId: i.elementId,
            params: {'field': i.detail ?? ''},
          ),
      ...textRules(merged.document),
      ...codeRules(merged.document, p.dpi),
    ];
    // Fixes computed on the merged copy must not write merged values back
    // into the template: re-target text fixes to keep the template text.
    final rebased = [for (final s in out) _rebase(s, doc)];
    rebased.sort((a, b) => b.level.index.compareTo(a.level.index));
    return rebased;
  }

  /// Applies every fixable suggestion once, in order, re-reviewing between
  /// steps so fixes do not fight. Returns the improved document.
  static LabelDocument applyAll(
    LabelDocument doc, {
    PrinterInfo? printer,
    DateTime? now,
    int maxSteps = 20,
  }) {
    var d = doc;
    final done = <String>{};
    for (var i = 0; i < maxSteps; i++) {
      final next = review(
        d,
        printer: printer,
        now: now,
      ).where((s) => s.fixable && done.add('${s.code}@${s.elementId}')).firstOrNull;
      if (next == null) break;
      d = next.fix!(d);
    }
    return d;
  }

  static Suggestion _rebase(Suggestion s, LabelDocument template) {
    final fix = s.fix;
    if (fix == null || s.elementId == null) return s;
    return Suggestion(
      s.code,
      s.level,
      elementId: s.elementId,
      params: s.params,
      fix: (d) {
        final fixed = fix(d).elementById(s.elementId!);
        final orig = d.elementById(s.elementId!);
        if (fixed == null || orig == null) return d;
        // Keep the template's own content; take only geometry and style.
        return replaceElement(
          d,
          s.elementId!,
          (_) => orig.withCommon(frame: fixed.frame, style: fixed.style),
        );
      },
    );
  }
}
