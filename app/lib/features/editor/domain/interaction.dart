import 'dart:math' as math;

import 'package:sls_core/sls_core.dart';
import 'package:sls_layout/sls_layout.dart';

/// Pure geometry used by the canvas gestures (kept out of widgets so it can
/// be unit tested).

/// Rotates (x, y) by [deg] degrees clockwise (screen coordinates, y down).
(double, double) rotateVec(double x, double y, double deg) {
  final r = deg * math.pi / 180;
  final c = math.cos(r), s = math.sin(r);
  return (x * c - y * s, x * s + y * c);
}

/// World position of a point given in the element's local, unrotated frame.
(double, double) localToWorld(Frame f, double lx, double ly) {
  final cx = f.x + f.width / 2, cy = f.y + f.height / 2;
  final (rx, ry) = rotateVec(lx - cx, ly - cy, f.rotation);
  return (cx + rx, cy + ry);
}

/// Resizes a possibly rotated frame by a drag of (dx, dy) in *world* hmm,
/// keeping the opposite handle fixed in world space.
Frame resizeRotated(
  Frame start,
  ResizeHandle handle,
  int dx,
  int dy, {
  bool keepAspect = false,
  int minSize = 10,
}) {
  if (start.rotation == 0) {
    return resizeFrame(start, handle, dx, dy, keepAspect: keepAspect, minSize: minSize);
  }
  final (ldx, ldy) = rotateVec(dx.toDouble(), dy.toDouble(), -start.rotation);
  final local = resizeFrame(
    start,
    handle,
    ldx.round(),
    ldy.round(),
    keepAspect: keepAspect,
    minSize: minSize,
  );
  final (ax, ay) = _anchor(start, handle);
  final (bx, by) = _anchor(local, handle);
  final (w0x, w0y) = localToWorld(start, ax, ay);
  final (w1x, w1y) = localToWorld(local, bx, by);
  return local.translate((w0x - w1x).round(), (w0y - w1y).round());
}

/// Local point opposite to [h] (the one that must not move).
(double, double) _anchor(Frame f, ResizeHandle h) {
  final x = h.movesLeft
      ? f.right.toDouble()
      : (h.movesRight ? f.left.toDouble() : f.x + f.width / 2);
  final y = h.movesTop
      ? f.bottom.toDouble()
      : (h.movesBottom ? f.top.toDouble() : f.y + f.height / 2);
  return (x, y);
}

/// Whether world point (px, py) lies on element [e] (rotation aware).
bool hitsElement(LabelElement e, double px, double py, {double tolerance = 0}) {
  final f = e.frame;
  final cx = f.x + f.width / 2, cy = f.y + f.height / 2;
  final (lx, ly) = rotateVec(px - cx, py - cy, -f.rotation);
  final hw = f.width / 2, hh = f.height / 2;
  if (e is LineElement) {
    // distance from point to the diagonal segment in local space
    final (ax, ay, bx, by) = (-hw, -hh, hw, hh);
    final vx = bx - ax, vy = by - ay;
    final len2 = vx * vx + vy * vy;
    final t = len2 == 0 ? 0.0 : (((lx - ax) * vx + (ly - ay) * vy) / len2).clamp(0.0, 1.0);
    final qx = ax + t * vx - lx, qy = ay + t * vy - ly;
    final tol = math.max(tolerance, e.style.strokeWidth / 2);
    return qx * qx + qy * qy <= tol * tol;
  }
  return lx.abs() <= hw + tolerance && ly.abs() <= hh + tolerance;
}

/// Topmost visible element under the point, or null.
LabelElement? hitTest(LabelDocument doc, double px, double py, {double tolerance = 0}) {
  final order = doc.paintOrder;
  for (var i = order.length - 1; i >= 0; i--) {
    final e = order[i];
    if (e.visible && hitsElement(e, px, py, tolerance: tolerance)) return e;
  }
  return null;
}

/// Angle (degrees, clockwise from "up") from the frame centre to a point,
/// optionally snapped to [step] degrees.
double angleTo(Frame f, double px, double py, {double? step}) {
  final cx = f.x + f.width / 2, cy = f.y + f.height / 2;
  var deg = math.atan2(px - cx, -(py - cy)) * 180 / math.pi;
  if (step != null && step > 0) deg = (deg / step).round() * step;
  return normalizeRotation(deg);
}

/// Axis-aligned world bounds of a (possibly rotated) frame.
(double, double, double, double) worldBounds(Frame f) {
  if (f.rotation == 0) {
    return (f.x.toDouble(), f.y.toDouble(), f.right.toDouble(), f.bottom.toDouble());
  }
  final pts = [
    localToWorld(f, f.left.toDouble(), f.top.toDouble()),
    localToWorld(f, f.right.toDouble(), f.top.toDouble()),
    localToWorld(f, f.right.toDouble(), f.bottom.toDouble()),
    localToWorld(f, f.left.toDouble(), f.bottom.toDouble()),
  ];
  return (
    pts.map((p) => p.$1).reduce(math.min),
    pts.map((p) => p.$2).reduce(math.min),
    pts.map((p) => p.$1).reduce(math.max),
    pts.map((p) => p.$2).reduce(math.max),
  );
}

/// Box (marquee) selection: ids of visible elements whose bounds touch the
/// rectangle spanned by two document points (drag direction does not matter).
Set<String> elementsInRect(LabelDocument doc, double x0, double y0, double x1, double y1) {
  final l = math.min(x0, x1), r = math.max(x0, x1);
  final t = math.min(y0, y1), b = math.max(y0, y1);
  return {
    for (final e in doc.elements)
      if (e.visible)
        if (worldBounds(e.frame) case (
          final el,
          final et,
          final er,
          final eb,
        ) when el <= r && er >= l && et <= b && eb >= t)
          e.id,
  };
}
