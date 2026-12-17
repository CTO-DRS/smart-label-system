import 'package:meta/meta.dart';

import 'ocr_mapping.dart';

/// One text line as Tesseract's result iterator reports it at
/// `RIL_TEXTLINE`: the text, its box in image pixels, the line confidence
/// (Tesseract gives 0..100; stored here as 0..1) and the index of the block
/// (`RIL_BLOCK`) it belongs to.
@immutable
class OcrLine {
  const OcrLine(this.text, this.rect, {required this.confidence, required this.block});

  factory OcrLine.fromMap(Map<Object?, Object?> m) => OcrLine(
    (m['text'] as String?) ?? '',
    OcrRect(
      (m['left'] as num).toDouble(),
      (m['top'] as num).toDouble(),
      (m['width'] as num).toDouble(),
      (m['height'] as num).toDouble(),
    ),
    confidence: ((m['confidence'] as num?) ?? 0).toDouble().clamp(0, 100) / 100,
    block: (m['block'] as num?)?.toInt() ?? 0,
  );

  final String text;
  final OcrRect rect;
  final double confidence;
  final int block;
}

/// Groups Tesseract lines into the blocks [mapOcrToLabel] expects, in
/// reading order of first appearance. Empty lines are dropped. A block's
/// text is its lines joined by `\n`, its box the union of the line boxes,
/// its line height the mean line box height, and its confidence the
/// **lowest** line confidence, so one doubtful line marks the block for
/// review.
List<OcrTextBlock> blocksFromLines(List<OcrLine> lines) {
  final groups = <int, List<OcrLine>>{};
  for (final l in lines) {
    if (l.text.trim().isEmpty || l.rect.width <= 0 || l.rect.height <= 0) continue;
    groups.putIfAbsent(l.block, () => []).add(l);
  }
  return [
    for (final g in groups.values)
      OcrTextBlock(
        g.map((l) => l.text.trim()).join('\n'),
        g.map((l) => l.rect).reduce((a, b) => a.union(b)),
        lineHeight: g.map((l) => l.rect.height).reduce((a, b) => a + b) / g.length,
        lines: g.length,
        confidence: g.map((l) => l.confidence).reduce((a, b) => a < b ? a : b),
      ),
  ];
}
