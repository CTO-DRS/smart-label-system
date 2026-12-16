import 'package:meta/meta.dart';

/// Position and size of an element, in hmm (0.01 mm), plus rotation.
///
/// `x`/`y` are the top-left corner of the *unrotated* box measured from the
/// top-left of the canvas. Rotation is applied around the box centre, in
/// degrees clockwise, normalized to `[0, 360)`.
@immutable
class Frame {
  const Frame({
    required this.x,
    required this.y,
    required this.width,
    required this.height,
    this.rotation = 0,
  });

  final int x;
  final int y;
  final int width;
  final int height;
  final double rotation;

  int get left => x;
  int get top => y;
  int get right => x + width;
  int get bottom => y + height;
  int get centerX => x + width ~/ 2;
  int get centerY => y + height ~/ 2;

  Frame copyWith({int? x, int? y, int? width, int? height, double? rotation}) => Frame(
    x: x ?? this.x,
    y: y ?? this.y,
    width: width ?? this.width,
    height: height ?? this.height,
    rotation: rotation == null ? this.rotation : normalizeRotation(rotation),
  );

  Frame translate(int dx, int dy) => copyWith(x: x + dx, y: y + dy);

  /// Smallest frame containing all [frames] (rotation ignored).
  static Frame union(Iterable<Frame> frames) {
    final it = frames.iterator;
    if (!it.moveNext()) {
      throw ArgumentError('union of empty frame list');
    }
    var l = it.current.left, t = it.current.top;
    var r = it.current.right, b = it.current.bottom;
    while (it.moveNext()) {
      final f = it.current;
      if (f.left < l) l = f.left;
      if (f.top < t) t = f.top;
      if (f.right > r) r = f.right;
      if (f.bottom > b) b = f.bottom;
    }
    return Frame(x: l, y: t, width: r - l, height: b - t);
  }

  bool containsPoint(int px, int py) => px >= left && px <= right && py >= top && py <= bottom;

  bool intersects(Frame o) =>
      left <= o.right && o.left <= right && top <= o.bottom && o.top <= bottom;

  Map<String, Object?> toJson() => {
    'x': x,
    'y': y,
    'w': width,
    'h': height,
    if (rotation != 0) 'rot': rotation,
  };

  @override
  bool operator ==(Object other) =>
      other is Frame &&
      other.x == x &&
      other.y == y &&
      other.width == width &&
      other.height == height &&
      other.rotation == rotation;

  @override
  int get hashCode => Object.hash(x, y, width, height, rotation);

  @override
  String toString() => 'Frame($x,$y ${width}x$height rot=$rotation)';
}

/// Normalizes an angle in degrees to `[0, 360)`.
double normalizeRotation(double deg) {
  if (!deg.isFinite) throw ArgumentError.value(deg, 'rotation', 'not finite');
  final r = deg % 360;
  return r < 0 ? r + 360 : (r == 360 ? 0 : r.toDouble());
}
