import 'package:sls_core/sls_core.dart';

/// The eight resize handles around a selection box.
enum ResizeHandle {
  topLeft,
  top,
  topRight,
  right,
  bottomRight,
  bottom,
  bottomLeft,
  left;

  bool get movesLeft => this == topLeft || this == left || this == bottomLeft;
  bool get movesRight => this == topRight || this == right || this == bottomRight;
  bool get movesTop => this == topLeft || this == top || this == topRight;
  bool get movesBottom => this == bottomLeft || this == bottom || this == bottomRight;
  bool get isCorner =>
      this == topLeft || this == topRight || this == bottomLeft || this == bottomRight;
}

/// Applies a handle drag of (dx, dy) hmm to [start] (in the element's
/// unrotated coordinate space).
///
/// The opposite edge stays fixed. Sizes never go below [minSize]; dragging
/// past the opposite edge clamps instead of flipping. With [keepAspect]
/// (corner handles only) the original aspect ratio is preserved.
Frame resizeFrame(
  Frame start,
  ResizeHandle handle,
  int dx,
  int dy, {
  bool keepAspect = false,
  int minSize = 10,
}) {
  var l = start.left, t = start.top, r = start.right, b = start.bottom;
  if (handle.movesLeft) l = (l + dx).clamp(-1 << 30, r - minSize);
  if (handle.movesRight) r = (r + dx).clamp(l + minSize, 1 << 30);
  if (handle.movesTop) t = (t + dy).clamp(-1 << 30, b - minSize);
  if (handle.movesBottom) b = (b + dy).clamp(t + minSize, 1 << 30);
  var w = r - l, h = b - t;
  if (keepAspect && handle.isCorner && start.width > 0 && start.height > 0) {
    final sx = w / start.width, sy = h / start.height;
    final scale = sx > sy ? sx : sy;
    w = (start.width * scale).round();
    h = (start.height * scale).round();
    if (w < minSize || h < minSize) {
      final up = minSize / (start.width < start.height ? start.width : start.height);
      w = (start.width * up).round();
      h = (start.height * up).round();
    }
    if (handle.movesLeft) l = start.right - w;
    if (handle.movesTop) t = start.bottom - h;
  }
  return Frame(x: l, y: t, width: w, height: h, rotation: start.rotation);
}
