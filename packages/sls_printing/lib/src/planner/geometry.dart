import 'dart:math' as math;

import 'package:sls_core/sls_core.dart';

/// Integer rectangle in printer dots.
typedef DotRect = ({int x, int y, int w, int h});

int hmmToDots(int hmm, int dpi) => Hmm(hmm).toDots(dpi);

/// Axis-aligned bounds in dots of a (possibly rotated about its centre)
/// frame, grown by [pad] dots.
DotRect frameBounds(Frame f, int dpi, {int pad = 0}) {
  final rad = f.rotation * math.pi / 180;
  final c = math.cos(rad).abs(), s = math.sin(rad).abs();
  final w = f.width * c + f.height * s, h = f.width * s + f.height * c;
  final cx = f.x + f.width / 2, cy = f.y + f.height / 2;
  final k = dpi / hmmPerInch;
  final x0 = ((cx - w / 2) * k).floor() - pad, y0 = ((cy - h / 2) * k).floor() - pad;
  final x1 = ((cx + w / 2) * k).ceil() + pad, y1 = ((cy + h / 2) * k).ceil() + pad;
  return (x: x0, y: y0, w: x1 - x0, h: y1 - y0);
}

bool rectsIntersect(DotRect a, DotRect b) =>
    a.x < b.x + b.w && b.x < a.x + a.w && a.y < b.y + b.h && b.y < a.y + a.h;

DotRect rectUnion(DotRect a, DotRect b) {
  final x = math.min(a.x, b.x), y = math.min(a.y, b.y);
  return (x: x, y: y, w: math.max(a.x + a.w, b.x + b.w) - x, h: math.max(a.y + a.h, b.y + b.h) - y);
}

/// Clips [r] to the label (0,0,w,h); null when nothing is left.
DotRect? clipRect(DotRect r, int w, int h) {
  final x0 = math.max(0, r.x), y0 = math.max(0, r.y);
  final x1 = math.min(w, r.x + r.w), y1 = math.min(h, r.y + r.h);
  return x1 <= x0 || y1 <= y0 ? null : (x: x0, y: y0, w: x1 - x0, h: y1 - y0);
}

/// Merges intersecting rectangles until none intersect.
List<DotRect> mergeRects(List<DotRect> input) {
  final rects = [...input];
  var changed = true;
  while (changed) {
    changed = false;
    outer:
    for (var i = 0; i < rects.length; i++) {
      for (var j = i + 1; j < rects.length; j++) {
        if (rectsIntersect(rects[i], rects[j])) {
          rects[i] = rectUnion(rects[i], rects[j]);
          rects.removeAt(j);
          changed = true;
          break outer;
        }
      }
    }
  }
  return rects;
}

/// True when an ARGB colour prints black on a thermal printer (luminance
/// below 50 % and mostly opaque).
bool isDarkColor(int argb) {
  final a = (argb >> 24) & 0xFF, r = (argb >> 16) & 0xFF;
  final g = (argb >> 8) & 0xFF, b = argb & 0xFF;
  return a >= 128 && (299 * r + 587 * g + 114 * b) ~/ 1000 < 128;
}
