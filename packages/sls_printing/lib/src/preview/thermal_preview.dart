import 'dart:typed_data';

import 'package:sls_core/sls_core.dart';

import '../barcode/symbols.dart';
import '../planner/geometry.dart';
import '../planner/native_rules.dart' show itemRects;
import '../planner/plan.dart';
import '../raster/mono_bitmap.dart';

/// What burns one dot of the thermal preview.
enum DotKind {
  /// White: the head does not heat this dot.
  blank,

  /// A dot of a bitmap block (`GW`, `^GFA`, `BITMAP` …), exactly as sent.
  bitmap,

  /// A dot of a native line, box or bar code bar, at the position the
  /// command gives (exact geometry; the printer draws it).
  native,

  /// A dot inside a resident-font text cell. The printer draws the glyphs
  /// itself, so these dots are the app's reference rendering of that text
  /// (or the whole cell without one): close, not exact.
  nativeText,
}

/// Which side of the printable area an element runs past.
enum ClipEdge { left, top, right, bottom }

/// A part of one element that the printer will not print.
class ClippedPart {
  const ClippedPart(this.elementId, this.edge, this.dots, {required this.pastHead});
  final String elementId;
  final ClipEdge edge;

  /// Width (left/right) or height (top/bottom) of the lost strip, in dots.
  final int dots;

  /// True when the lost part also lies past the print head itself, not only
  /// past the label stock (right edge only).
  final bool pastHead;
}

/// The printed label as dots, built from a [PrintPlan] without a second
/// renderer: bitmap blocks are copied bit for bit, native boxes, fills and
/// bars are placed from their commands, and native text takes its dots from
/// [reference] inside the text cell. The printer draws native items first
/// and bitmap blocks last, over them (EPL Programming Guide p.34), so blocks
/// overwrite what is under them here too.
class ThermalPreview {
  ThermalPreview._(this.width, this.height, this.dpi, this.headDots, this._kinds, this.clipped);

  final int width, height, dpi;

  /// Print-head width in dots (≥ [width] unless the stock is cut to it).
  final int headDots;
  final Uint8List _kinds;
  final List<ClippedPart> clipped;

  DotKind kindAt(int x, int y) => DotKind.values[_kinds[y * width + x]];

  /// Dots of each kind.
  Map<DotKind, int> get counts {
    final n = List.filled(DotKind.values.length, 0);
    for (final k in _kinds) {
      n[k]++;
    }
    return {for (final k in DotKind.values) k: n[k.index]};
  }

  /// Ids of elements that lose any part.
  Set<String> get clippedIds => {for (final c in clipped) c.elementId};

  /// Runs of equal kind along row [y]: (start x, length, kind), blanks left
  /// out. What a painter draws, one rectangle per run.
  Iterable<(int, int, DotKind)> runs(int y) sync* {
    var x = 0;
    final row = y * width;
    while (x < width) {
      final k = _kinds[row + x];
      var e = x + 1;
      while (e < width && _kinds[row + e] == k) {
        e++;
      }
      if (k != 0) yield (x, e - x, DotKind.values[k]);
      x = e;
    }
  }
}

/// Builds the [ThermalPreview] of [plan]. [doc] (the merged document the
/// plan was made from) and the media offsets find the clipped parts;
/// [reference] (the label rendered at the plan's dpi, offsets applied, as
/// the print dialog already has it) gives native text its glyph dots.
ThermalPreview buildThermalPreview(
  PrintPlan plan, {
  required int headDots,
  LabelDocument? doc,
  int offsetXDots = 0,
  int offsetYDots = 0,
  MonoBitmap? reference,
}) {
  final w = plan.widthDots, h = plan.heightDots;
  final kinds = Uint8List(w * h);
  void put(int x0, int y0, int rw, int rh, DotKind k) {
    final r = clipRect((x: x0, y: y0, w: rw, h: rh), w, h);
    if (r == null) return;
    for (var y = r.y; y < r.y + r.h; y++) {
      kinds.fillRange(y * w + r.x, y * w + r.x + r.w, k.index);
    }
  }

  for (final item in plan.items) {
    switch (item) {
      case NativeText():
        final cell = clipRect(itemRects(item, plan.dpi).first, w, h);
        if (cell == null) break;
        for (var y = cell.y; y < cell.y + cell.h; y++) {
          for (var x = cell.x; x < cell.x + cell.w; x++) {
            final ref = reference;
            final dark = ref == null || (x < ref.width && y < ref.height && ref.getPixel(x, y));
            if (dark) kinds[y * w + x] = DotKind.nativeText.index;
          }
        }
      case NativeBarcode(:final symbology, :final data, :final moduleDots, :final heightDots):
        for (final (bx, by, bw, bh) in linearBars(
          encodeLinear(symbology, data),
          moduleDots,
          heightDots,
        )) {
          put(item.x + bx, item.y + by, bw, bh, DotKind.native);
        }
      case NativeMatrix(:final data, :final moduleDots):
        final m = encodeGs1DataMatrix(data);
        for (var my = 0; my < m.size; my++) {
          for (var mx = 0; mx < m.size; mx++) {
            if (!m.isDark(mx, my)) continue;
            put(
              item.x + mx * moduleDots,
              item.y + my * moduleDots,
              moduleDots,
              moduleDots,
              DotKind.native,
            );
          }
        }
      case NativeFill() || NativeBox():
        for (final r in itemRects(item, plan.dpi)) {
          put(r.x, r.y, r.w, r.h, DotKind.native);
        }
      case RasterBlock():
        break;
    }
  }
  for (final b in plan.items.whereType<RasterBlock>()) {
    final bmp = b.bitmap;
    for (var y = 0; y < bmp.height && b.y + y < h; y++) {
      for (var x = 0; x < bmp.width && b.x + x < w; x++) {
        if (b.x + x < 0 || b.y + y < 0) continue;
        kinds[(b.y + y) * w + b.x + x] = bmp.getPixel(x, y)
            ? DotKind.bitmap.index
            : DotKind.blank.index;
      }
    }
  }
  return ThermalPreview._(
    w,
    h,
    plan.dpi,
    headDots,
    kinds,
    doc == null ? const [] : _clipped(doc, plan, headDots, offsetXDots, offsetYDots),
  );
}

List<ClippedPart> _clipped(LabelDocument doc, PrintPlan plan, int head, int dx, int dy) {
  final out = <ClippedPart>[];
  for (final e in doc.paintOrder) {
    if (!e.visible) continue;
    final r = frameBounds(e.frame, plan.dpi);
    final x0 = r.x + dx, y0 = r.y + dy, x1 = x0 + r.w, y1 = y0 + r.h;
    if (x0 < 0) out.add(ClippedPart(e.id, ClipEdge.left, -x0, pastHead: false));
    if (y0 < 0) out.add(ClippedPart(e.id, ClipEdge.top, -y0, pastHead: false));
    if (x1 > plan.widthDots) {
      out.add(ClippedPart(e.id, ClipEdge.right, x1 - plan.widthDots, pastHead: x1 > head));
    }
    if (y1 > plan.heightDots) {
      out.add(ClippedPart(e.id, ClipEdge.bottom, y1 - plan.heightDots, pastHead: false));
    }
  }
  return out;
}
