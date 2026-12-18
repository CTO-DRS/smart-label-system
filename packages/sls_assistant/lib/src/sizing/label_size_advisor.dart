import 'dart:math' as math;

import 'package:sls_core/sls_core.dart';
import 'package:sls_printing/sls_printing.dart';

import '../advisor/rules_codes.dart' show minModuleHmm;
import '../advisor/rules_text.dart' show minArabicPt, minLatinPt;
import '../advisor/suggestion.dart' show hasArabic;

/// What stops a design from shrinking further.
enum SizeLimitKind { text, barcodeWidth, barcodeHeight, qr }

/// One element's lower bound on the uniform scale factor.
class SizeLimit {
  const SizeLimit(this.kind, this.elementId, this.minScale, this.need);
  final SizeLimitKind kind;
  final String elementId;
  final double minScale;

  /// The readable minimum: pt for text, hmm for bar code width / bar
  /// height / QR side.
  final double need;
}

/// Smallest text height in dots a print head resolves: EPL2 resident font 1
/// is a 12-dot cell at 203 dpi, the smallest the printer itself uses (EPL
/// Programming Guide p.44); Arabic joins, dots and marks need about 7 pt
/// (19 dots at 203 dpi).
const minLatinTextDots = 12, minArabicTextDots = 19;

/// A QR module needs at least 3 dots to scan reliably on direct thermal.
const minQrModuleDots = 3;

/// Lowest bar height (hmm) before a scanner struggles, as the advisor uses.
const minBarHeightHmm = 500;

/// The «مقاس أنسب» answer.
class SizeSuggestion {
  const SizeSuggestion({
    required this.stock,
    required this.scale,
    required this.minScale,
    required this.limit,
    required this.isCurrent,
    required this.reason,
    required this.skippedTooWide,
  });

  /// Smallest stock that fits, or null when none does.
  final LabelStockPreset? stock;

  /// Uniform factor [apply] uses for [stock] (fills it, aspect kept).
  final double scale;

  /// Smallest factor that keeps everything readable at the printer's dpi.
  final double minScale;
  final SizeLimit? limit;

  /// The design already has the suggested size.
  final bool isCurrent;

  /// Why, in Arabic.
  final String reason;

  /// Stocks left out because they are wider than the print head.
  final int skippedTooWide;
}

/// Suggests the smallest label stock on which a design stays readable at the
/// printer's resolution, and scales the design onto it. Pure Dart.
abstract final class LabelSizeAdvisor {
  /// Lower bounds per element (text size, bar module and height, QR module).
  static List<SizeLimit> limits(LabelDocument doc, int dpi) {
    final out = <SizeLimit>[];
    double dotsToHmm(num d) => d * 2540 / dpi;
    for (final e in doc.elements.where((e) => e.visible)) {
      switch (e) {
        case TextElement(:final text, :final style) when text.trim().isNotEmpty:
          final ar = hasArabic(text);
          final byDots = (ar ? minArabicTextDots : minLatinTextDots) * 72 / dpi;
          final pt = math.max(ar ? minArabicPt : minLatinPt, byDots);
          out.add(SizeLimit(SizeLimitKind.text, e.id, pt / style.fontSizePt, pt));
        case BarcodeElement(:final symbology, :final data, :final showText):
          final LinearSymbol sym;
          try {
            sym = encodeLinear(symbology, data);
          } on SymbolEncodingException {
            continue;
          }
          final dots = (minModuleHmm(symbology) * dpi / 2540).ceil();
          final w = dotsToHmm(sym.modules * dots);
          out.add(SizeLimit(SizeLimitKind.barcodeWidth, e.id, w / e.frame.width, w));
          final bars = showText ? e.frame.height * 3 / 4 : e.frame.height.toDouble();
          out.add(
            SizeLimit(
              SizeLimitKind.barcodeHeight,
              e.id,
              minBarHeightHmm / bars,
              minBarHeightHmm * 1.0,
            ),
          );
        case QrElement(:final data, :final errorCorrection) when data.isNotEmpty:
          final MatrixSymbol sym;
          try {
            sym = encodeQr(data, errorCorrection);
          } on SymbolEncodingException {
            continue;
          }
          final side = math.min(e.frame.width, e.frame.height);
          final need = dotsToHmm(sym.size * minQrModuleDots);
          out.add(SizeLimit(SizeLimitKind.qr, e.id, need / side, need));
        default:
          break;
      }
    }
    return out;
  }

  /// Factor that fits [doc] onto [w] × [h] hmm with its aspect kept.
  static double fitScale(LabelDocument doc, int w, int h) =>
      math.min(w / doc.canvas.width, h / doc.canvas.height);

  /// Filters [stocks] to the print head ([headWidthHmm]), keeps those on
  /// which every [limits] bound holds, and picks the smallest by area (then
  /// the one closest to the readable minimum).
  static SizeSuggestion suggest(
    LabelDocument doc, {
    required int dpi,
    required int headWidthHmm,
    required List<LabelStockPreset> stocks,
  }) {
    final ls = limits(doc, dpi);
    final limit = ls.isEmpty ? null : ls.reduce((a, b) => b.minScale > a.minScale ? b : a);
    final minScale = limit?.minScale ?? 0;
    final usable = stocks.where((s) => s.widthHmm <= headWidthHmm).toList();
    final fits =
        usable.where((s) => fitScale(doc, s.widthHmm, s.heightHmm) >= minScale - 1e-6).toList()
          ..sort((a, b) {
            final c = (a.widthHmm * a.heightHmm).compareTo(b.widthHmm * b.heightHmm);
            if (c != 0) return c;
            return fitScale(
              doc,
              a.widthHmm,
              a.heightHmm,
            ).compareTo(fitScale(doc, b.widthHmm, b.heightHmm));
          });
    final stock = fits.firstOrNull;
    final scale = stock == null ? minScale : fitScale(doc, stock.widthHmm, stock.heightHmm);
    final current =
        stock != null && stock.widthHmm == doc.canvas.width && stock.heightHmm == doc.canvas.height;
    return SizeSuggestion(
      stock: stock,
      scale: scale,
      minScale: minScale,
      limit: limit,
      isCurrent: current,
      reason: _reason(doc, dpi, stock, limit, minScale, current),
      skippedTooWide: stocks.length - usable.length,
    );
  }

  /// [doc] scaled uniformly onto [w] × [h] hmm and centred: frames, font
  /// sizes, stroke widths and corner radii.
  static LabelDocument apply(LabelDocument doc, int w, int h) {
    final s = fitScale(doc, w, h);
    final ox = (w - doc.canvas.width * s) / 2, oy = (h - doc.canvas.height * s) / 2;
    int sc(int v) => (v * s).round();
    LabelElement scaleOne(LabelElement e) {
      final f = e.frame;
      final st = e.style;
      final out = e.withCommon(
        frame: Frame(
          x: (f.x * s + ox).round(),
          y: (f.y * s + oy).round(),
          width: math.max(1, sc(f.width)),
          height: math.max(1, sc(f.height)),
          rotation: f.rotation,
        ),
        style: st.copyWith(
          fontSizePt: (st.fontSizePt * s * 2).round() / 2,
          strokeWidth: st.strokeWidth == 0 ? 0 : math.max(1, sc(st.strokeWidth)),
        ),
      );
      return out is RectElement ? out.copyWith(cornerRadius: sc(out.cornerRadius)) : out;
    }

    return doc.copyWith(
      canvas: doc.canvas.copyWith(width: w, height: h, cornerRadius: sc(doc.canvas.cornerRadius)),
      elements: [for (final e in doc.elements) scaleOne(e)],
    );
  }

  static String _mm(num hmm) => (hmm / 100).toStringAsFixed(1);

  static String _limitText(LabelDocument doc, SizeLimit l, int dpi) {
    final e = doc.elementById(l.elementId);
    final name = e?.name ?? (e is TextElement ? e.text : '');
    final who = name.isEmpty ? '' : ' «$name»';
    return switch (l.kind) {
      SizeLimitKind.text =>
        'النص$who يحتاج ${l.need.toStringAsFixed(1)} نقطة طباعية على الأقل ليُقرأ على $dpi نقطة/بوصة',
      SizeLimitKind.barcodeWidth =>
        'الباركود$who يحتاج عرضًا لا يقل عن ${_mm(l.need)} مم ليبقى كل خط بعرض مقروء على $dpi نقطة/بوصة',
      SizeLimitKind.barcodeHeight => 'خطوط الباركود$who تحتاج ارتفاعًا لا يقل عن ${_mm(l.need)} مم',
      SizeLimitKind.qr =>
        'رمز QR$who يحتاج ${_mm(l.need)} مم على الأقل ليكون لكل مربع منه $minQrModuleDots نقاط',
    };
  }

  static String _reason(
    LabelDocument doc,
    int dpi,
    LabelStockPreset? stock,
    SizeLimit? limit,
    double minScale,
    bool current,
  ) {
    final why = limit == null
        ? 'لا يحوي التصميم نصًا أو رموزًا تمنع تصغيره'
        : _limitText(doc, limit, dpi);
    if (stock == null) {
      final w = _mm(doc.canvas.width * minScale), h = _mm(doc.canvas.height * minScale);
      return 'لا يتسع أي مقاس متاح للتصميم مقروءًا: يلزم \u2066$w × $h\u2069 مم على الأقل، لأن $why.';
    }
    final size = '\u2066${_mm(stock.widthHmm)} × ${_mm(stock.heightHmm)}\u2069 مم';
    if (current) return 'المقاس الحالي ($size) هو أصغر مقاس مناسب، لأن $why.';
    return 'أصغر مقاس يتسع للتصميم مقروءًا هو $size، لأن $why.';
  }
}
