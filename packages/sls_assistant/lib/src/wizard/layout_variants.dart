import 'package:meta/meta.dart';
import 'package:sls_core/sls_core.dart';
import 'package:sls_layout/sls_layout.dart';

import 'question_graph.dart';
import 'variant_scoring.dart';
import 'wizard_answers.dart';

/// One proposed layout with its scores.
@immutable
class LayoutVariant {
  const LayoutVariant(this.key, this.name, this.document, this.score);

  /// `stacked`, `split` or `hero`.
  final String key;
  final LocalText name;
  final LabelDocument document;
  final VariantScore score;
}

enum _K { title, titleEn, address, price, meta, code }

typedef _Block = ({_K k, double w, String text, bool bold});

/// Turns wizard answers into 2–3 scored layouts, offline. Text is static
/// (the answers themselves) so "print now" prints exactly what was typed;
/// long names are shrunk and, if needed, wrapped to two lines.
abstract final class LayoutVariantEngine {
  static List<LayoutVariant> generate(
    WizardAnswers a, {
    required String id,
    int dpi = 203,
    int max = 3,
  }) {
    final blocks = _blocks(a);
    final out = <LayoutVariant>[
      _build(a, id, dpi, 'stacked', const LocalText('عمودي', 'Stacked'), _stacked(a, blocks)),
      if (blocks.any((b) => b.k == _K.code) || blocks.length > 2)
        _build(a, id, dpi, 'split', const LocalText('جانبي', 'Side by side'), _split(a, blocks)),
      _build(
        a,
        id,
        dpi,
        'hero',
        a.priceLed
            ? const LocalText('السعر بارز', 'Big price')
            : const LocalText('الرمز أولاً', 'Code first'),
        _hero(a, blocks),
      ),
    ]..sort((x, y) => y.score.total.compareTo(x.score.total));
    return out.take(max.clamp(2, 3)).toList();
  }

  static List<_Block> _blocks(WizardAnswers a) {
    final ship = a.purpose == LabelPurpose.shipping;
    final titleEn = a.english ? (a.nameEn ?? (a.arabic ? null : a.name)) : null;
    return [
      if (a.arabic && a.name != null)
        (k: _K.title, w: ship ? 0.2 : 0.26, text: a.name!, bold: true),
      if (titleEn != null) (k: _K.titleEn, w: 0.17, text: titleEn, bold: !a.arabic),
      if (a.address != null) (k: _K.address, w: 0.3, text: a.address!, bold: false),
      if (a.priceText != null) (k: _K.price, w: 0.26, text: a.priceText!, bold: true),
      for (final m in [a.dateText, a.batchText, a.extra])
        if (m != null) (k: _K.meta, w: 0.12, text: m, bold: false),
      if (a.hasCode) (k: _K.code, w: a.qr ? 0.0 : 0.4, text: a.code!, bold: false),
    ];
  }

  static void _place(
    RelativeLayout l,
    WizardAnswers a,
    _Block b,
    double x,
    double y,
    double w,
    double h,
  ) {
    if (b.k == _K.code) {
      if (a.qr) {
        l.qr(x, y, w < h ? w : h, sample: b.text);
      } else {
        l.barcode(x, y, w, h, symbology: a.symbology!, sample: b.text, field: null);
      }
      return;
    }
    l.text(x, y, w, h, b.text, bold: b.bold);
  }

  /// Blocks top to bottom; a QR takes a square column on the end side.
  static RelativeLayout _column(
    WizardAnswers a,
    List<_Block> blocks, {
    double x0 = 0,
    double w = 1,
  }) {
    final l = RelativeLayout(a.widthHmm, a.heightHmm);
    final qr = a.qr ? blocks.where((b) => b.k == _K.code).firstOrNull : null;
    final rows = blocks.where((b) => b != qr).toList();
    final colW = qr == null ? 0.0 : (a.heightHmm / a.widthHmm * 0.9).clamp(0.25, 0.45);
    final textW = w - colW - (qr == null ? 0 : 0.03);
    final total = rows.fold(0.0, (s, b) => s + b.w);
    var y = 0.0;
    for (final b in rows) {
      final h = b.w / total;
      _place(l, a, b, x0, y, textW, h * 0.94);
      y += h;
    }
    if (qr != null) _place(l, a, qr, 1 - colW, 0.04, colW, 0.92);
    return l;
  }

  static RelativeLayout _stacked(WizardAnswers a, List<_Block> b) => _column(a, b);

  static RelativeLayout _hero(WizardAnswers a, List<_Block> b) {
    final lead = a.priceLed ? _K.price : _K.code;
    final first = b.where((x) => x.k == lead).toList();
    final rest = b.where((x) => x.k != lead).toList();
    final boosted = [for (final f in first) (k: f.k, w: f.w * 1.6, text: f.text, bold: f.bold)];
    return _column(a, [...boosted, ...rest]);
  }

  /// Titles across the top; the rest in two columns (text | code).
  static RelativeLayout _split(WizardAnswers a, List<_Block> b) {
    final l = RelativeLayout(a.widthHmm, a.heightHmm);
    final top = b.where((x) => x.k == _K.title || x.k == _K.titleEn).toList();
    final code = b.where((x) => x.k == _K.code).firstOrNull;
    final side = b.where((x) => !top.contains(x) && x != code).toList();
    final topH = top.isEmpty ? 0.0 : (top.length == 1 ? 0.32 : 0.44);
    var y = 0.0;
    for (final t in top) {
      final h = topH * t.w / top.fold(0.0, (s, x) => s + x.w);
      _place(l, a, t, 0, y, 1, h * 0.94);
      y += h;
    }
    final restH = 1 - topH;
    final leftW = code == null ? 1.0 : 0.46;
    final total = side.fold(0.0, (s, x) => s + x.w);
    var sy = topH;
    for (final s in side) {
      final h = restH * s.w / total;
      _place(l, a, s, 0, sy, leftW, h * 0.94);
      sy += h;
    }
    if (code != null) {
      final x = side.isEmpty ? 0.0 : 0.5;
      _place(l, a, code, x, topH + 0.02, 1 - x, restH - 0.02);
    }
    return l;
  }

  static LayoutVariant _build(
    WizardAnswers a,
    String id,
    int dpi,
    String key,
    LocalText name,
    RelativeLayout l,
  ) {
    final minPt = minFontPt(dpi);
    final overflow = <String>{};
    final elements = [
      for (final e in l.build())
        if (e is TextElement)
          () {
            final (t, ok) = autoFitText(e, minPt);
            if (!ok) overflow.add(t.id);
            return t;
          }()
        else
          e,
    ];
    final primaryText = a.priceLed ? a.priceText : (a.arabic ? a.name : (a.nameEn ?? a.name));
    final primary = elements.whereType<TextElement>().where((t) => t.text == primaryText);
    final doc = LabelDocument(
      id: id,
      name: '${a.name ?? a.nameEn ?? 'ملصق'} ${a.widthHmm ~/ 100}×${a.heightHmm ~/ 100}',
      canvas: LabelCanvas(width: a.widthHmm, height: a.heightHmm),
      elements: elements,
      meta: {'generatedBy': 'wizard', 'variant': key},
    );
    final score = scoreLayout(doc, dpi, primaryId: primary.firstOrNull?.id, overflow: overflow);
    return LayoutVariant(key, name, doc, score);
  }
}
