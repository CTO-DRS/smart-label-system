import 'dart:ui';

import 'package:flutter/foundation.dart';

/// Maps document hmm coordinates to screen pixels and back.
@immutable
class ViewTransform {
  const ViewTransform({required this.origin, required this.scale});

  /// Screen position of the canvas top-left corner.
  final Offset origin;

  /// Pixels per hmm.
  final double scale;

  Offset toScreen(num x, num y) => Offset(origin.dx + x * scale, origin.dy + y * scale);

  (double, double) toDoc(Offset p) => ((p.dx - origin.dx) / scale, (p.dy - origin.dy) / scale);

  double len(num hmm) => hmm * scale;

  /// Transform that fits a [w]x[h] hmm canvas into [viewport] with [padding].
  static ViewTransform fit(int w, int h, Size viewport, {double padding = 32}) {
    final sx = (viewport.width - 2 * padding) / w;
    final sy = (viewport.height - 2 * padding) / h;
    final s = (sx < sy ? sx : sy).clamp(0.005, 10.0);
    return ViewTransform(
      origin: Offset((viewport.width - w * s) / 2, (viewport.height - h * s) / 2),
      scale: s,
    );
  }

  /// Zooms by [factor] keeping [focal] (screen point) fixed.
  ViewTransform zoomAt(Offset focal, double factor, {double min = 0.005, double max = 10}) {
    final s = (scale * factor).clamp(min, max);
    final f = s / scale;
    return ViewTransform(origin: focal - (focal - origin) * f, scale: s);
  }

  ViewTransform pan(Offset delta) => ViewTransform(origin: origin + delta, scale: scale);

  @override
  bool operator ==(Object other) =>
      other is ViewTransform && other.origin == origin && other.scale == scale;

  @override
  int get hashCode => Object.hash(origin, scale);
}
