import 'dart:math' as math;

import 'package:meta/meta.dart';
import 'package:sls_core/sls_core.dart';

/// An axis-aligned box in image pixels.
@immutable
class OcrRect {
  const OcrRect(this.left, this.top, this.width, this.height);
  final double left, top, width, height;
  double get right => left + width;
  double get bottom => top + height;

  OcrRect union(OcrRect o) {
    final l = math.min(left, o.left), t = math.min(top, o.top);
    return OcrRect(l, t, math.max(right, o.right) - l, math.max(bottom, o.bottom) - t);
  }

  /// Share of this box's area that lies inside [o] (0..1).
  double coveredBy(OcrRect o) {
    final w = math.min(right, o.right) - math.max(left, o.left);
    final h = math.min(bottom, o.bottom) - math.max(top, o.top);
    if (w <= 0 || h <= 0 || width <= 0 || height <= 0) return 0;
    return (w * h) / (width * height);
  }
}

/// One recognised text block (one or more lines), as the OCR engine
/// reports it. [lineHeight] is the average line box height in pixels.
/// [confidence] is the engine's score (0..1) when it gives one (Tesseract);
/// ML Kit gives none (null).
@immutable
class OcrTextBlock {
  const OcrTextBlock(
    this.text,
    this.rect, {
    required this.lineHeight,
    this.lines = 1,
    this.confidence,
  });
  final String text;
  final OcrRect rect;
  final double lineHeight;
  final int lines;
  final double? confidence;
}

enum OcrCodeFormat { ean13, ean8, upca, code128, code39, qr, other }

/// One bar code or QR code found in the photo.
@immutable
class OcrCode {
  const OcrCode(this.value, this.format, this.rect);
  final String value;
  final OcrCodeFormat format;
  final OcrRect rect;
}

/// Everything read from one photo.
@immutable
class OcrScan {
  const OcrScan({
    required this.imageWidth,
    required this.imageHeight,
    this.blocks = const [],
    this.codes = const [],
  });
  final double imageWidth, imageHeight;
  final List<OcrTextBlock> blocks;
  final List<OcrCode> codes;
}

@immutable
class OcrMapResult {
  const OcrMapResult(
    this.document, {
    required this.texts,
    required this.codes,
    required this.skipped,
    this.lowConfidence = const {},
  });
  final LabelDocument document;
  final int texts, codes;

  /// Ids of text elements the engine was unsure about (confidence below the
  /// threshold); the OCR screen marks them «راجع».
  final Set<String> lowConfidence;

  /// Blocks dropped as noise or as the digits printed under a bar code.
  final int skipped;
  bool get isEmpty => texts + codes == 0;
}

const _cur = r'(?:SAR|SR|AED|USD|EUR|\$|€|£|ر\.?\s?س\.?|ريال|ر\.س)';
final _price = RegExp(
  '^(?:$_cur\\s*)?\\d{1,6}(?:[.,٫]\\d{1,2})?(?:\\s*$_cur)?\$',
  caseSensitive: false,
);

/// Arabic-Indic (٠-٩) and Eastern Arabic-Indic (۰-۹) digits as ASCII, for
/// price and code detection only (the element keeps the text as read).
String asciiDigits(String s) => s.replaceAllMapped(RegExp('[٠-٩۰-۹]'), (m) {
  final c = m[0]!.codeUnitAt(0);
  return String.fromCharCode(0x30 + (c >= 0x06F0 ? c - 0x06F0 : c - 0x0660));
});

bool _isPrice(String t) => _price.hasMatch(asciiDigits(t));

/// Turns an OCR result into a new design of [widthHmm] × [heightHmm]:
/// keeps the layout of the photo (scaled to fit inside [marginHmm]), one
/// text element per block with a font size from its line height, and one
/// bar code/QR element per code. Element names follow the product fields
/// (`اسم` for the largest text, `سعر` for a price, `باركود`) so «املأ من
/// منتج» and batch printing work on the result. Pure: no Flutter, no ML.
OcrMapResult mapOcrToLabel(
  OcrScan scan, {
  required String id,
  required int widthHmm,
  required int heightHmm,
  String name = 'ملصق من صورة',
  int marginHmm = 150,
  double lowConfidenceBelow = 0.7,
}) {
  var skipped = 0;
  final codes = [
    for (final c in scan.codes)
      if (c.value.trim().isNotEmpty) c,
  ];
  final blocks = <OcrTextBlock>[];
  final promoted = <OcrCode>[];
  for (final b in scan.blocks) {
    final text = b.text.replaceAll(RegExp(r'[ \t]+'), ' ').trim();
    final compact = asciiDigits(text.replaceAll(' ', ''));
    final underCode = codes.any((c) => c.value == compact || b.rect.coveredBy(c.rect) > 0.6);
    if (text.isEmpty || (text.length < 2 && !RegExp(r'\d').hasMatch(text)) || underCode) {
      skipped++;
      continue;
    }
    final gtin = codes.isEmpty ? _gtinFormat(compact) : null;
    if (gtin != null) {
      promoted.add(OcrCode(compact, gtin, b.rect));
      continue;
    }
    blocks.add(
      OcrTextBlock(
        text,
        b.rect,
        lineHeight: b.lineHeight,
        lines: b.lines,
        confidence: b.confidence,
      ),
    );
  }
  final allCodes = [...codes, ...promoted];
  final rects = [for (final b in blocks) b.rect, for (final c in allCodes) c.rect];
  final elements = <LabelElement>[];
  final low = <String>{};
  if (rects.isNotEmpty) {
    final box = rects.reduce((a, b) => a.union(b));
    final availW = widthHmm - 2 * marginHmm, availH = heightHmm - 2 * marginHmm;
    final k = math.min(availW / math.max(box.width, 1), availH / math.max(box.height, 1));
    final ox = marginHmm + (availW - box.width * k) / 2,
        oy = marginHmm + (availH - box.height * k) / 2;
    Frame frame(OcrRect r, {int minH = 0}) {
      final x = (ox + (r.left - box.left) * k).round(), y = (oy + (r.top - box.top) * k).round();
      final w = math.max(100, (r.width * k).round());
      final h = math.max(math.max(100, minH), (r.height * k).round());
      return Frame(
        x: x.clamp(0, widthHmm - 100),
        y: y.clamp(0, heightHmm - 100),
        width: math.min(w, widthHmm - x.clamp(0, widthHmm - 100)),
        height: math.min(h, heightHmm - y.clamp(0, heightHmm - 100)),
      );
    }

    final largest = blocks.isEmpty
        ? null
        : blocks
              .where((b) => !_isPrice(b.text))
              .fold<OcrTextBlock?>(
                null,
                (m, b) => m == null || b.lineHeight > m.lineHeight ? b : m,
              );
    var n = 0, priceDone = false;
    final ordered = [...blocks]..sort((a, b) => a.rect.top.compareTo(b.rect.top));
    for (final b in ordered) {
      final pt = (b.lineHeight * k / 35.28 / 1.15).clamp(5.0, 72.0);
      final isPrice = !priceDone && _isPrice(b.text);
      priceDone |= isPrice;
      final role = identical(b, largest) ? 'اسم' : (isPrice ? 'سعر' : 'نص ${++n}');
      final conf = b.confidence;
      if (conf != null && conf < lowConfidenceBelow) low.add('ocr-${elements.length + 1}');
      elements.add(
        TextElement(
          ElementCommon(
            id: 'ocr-${elements.length + 1}',
            name: role,
            frame: frame(b.rect, minH: (pt * 35.28 * 1.2 * b.lines).round()),
            zIndex: elements.length,
            style: ElementStyle(
              fontSizePt: (pt * 2).roundToDouble() / 2,
              bold: identical(b, largest),
            ),
          ),
          text: b.text,
          maxLines: b.lines > 1 ? b.lines : null,
        ),
      );
    }
    var codeNo = 0;
    for (final c in allCodes) {
      final common = ElementCommon(
        id: 'ocr-${elements.length + 1}',
        name: codeNo++ == 0 ? 'باركود' : 'باركود $codeNo',
        frame: frame(c.rect, minH: c.format == OcrCodeFormat.qr ? 0 : 600),
        zIndex: elements.length,
      );
      if (c.format == OcrCodeFormat.qr) {
        final f = common.frame, side = math.min(f.width, f.height);
        elements.add(
          QrElement(
            common.copyWith(
              frame: Frame(x: f.x, y: f.y, width: side, height: side),
            ),
            data: c.value,
          ),
        );
        continue;
      }
      final sym = _symbology(c);
      if (sym == null) {
        skipped++;
        continue;
      }
      elements.add(BarcodeElement(common, symbology: sym, data: c.value));
    }
  }
  final texts = elements.whereType<TextElement>().length;
  return OcrMapResult(
    LabelDocument(
      id: id,
      name: name,
      canvas: LabelCanvas(width: widthHmm, height: heightHmm),
      elements: elements,
    ),
    texts: texts,
    codes: elements.length - texts,
    skipped: skipped,
    lowConfidence: low,
  );
}

/// The symbology a code can be drawn with, or null when no supported one
/// accepts its data.
BarcodeSymbology? _symbology(OcrCode c) {
  final wanted = switch (c.format) {
    OcrCodeFormat.ean13 => BarcodeSymbology.ean13,
    OcrCodeFormat.ean8 => BarcodeSymbology.ean8,
    OcrCodeFormat.upca => BarcodeSymbology.upca,
    OcrCodeFormat.code39 => BarcodeSymbology.code39,
    _ => BarcodeSymbology.code128,
  };
  if (barcodeDataError(wanted, c.value) == null) return wanted;
  return barcodeDataError(BarcodeSymbology.code128, c.value) == null
      ? BarcodeSymbology.code128
      : null;
}

/// A printed GTIN (8, 12 or 13 digits with a correct check digit).
OcrCodeFormat? _gtinFormat(String s) {
  if (!RegExp(r'^\d+$').hasMatch(s)) return null;
  final (fmt, sym) = switch (s.length) {
    13 => (OcrCodeFormat.ean13, BarcodeSymbology.ean13),
    12 => (OcrCodeFormat.upca, BarcodeSymbology.upca),
    8 => (OcrCodeFormat.ean8, BarcodeSymbology.ean8),
    _ => (null, null),
  };
  if (fmt == null || barcodeDataError(sym!, s) != null) return null;
  return fmt;
}
