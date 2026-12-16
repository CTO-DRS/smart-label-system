import 'package:meta/meta.dart';
import 'package:sls_core/sls_core.dart';

@immutable
class SnapSettings {
  const SnapSettings({
    this.gridEnabled = true,
    this.gridSize = 100,
    this.guidesEnabled = true,
    this.threshold = 80,
  });

  final bool gridEnabled;

  /// Grid pitch in hmm (100 = 1 mm).
  final int gridSize;
  final bool guidesEnabled;

  /// Max distance (hmm) at which an edge snaps to a guide.
  final int threshold;

  SnapSettings copyWith({bool? gridEnabled, int? gridSize, bool? guidesEnabled, int? threshold}) =>
      SnapSettings(
        gridEnabled: gridEnabled ?? this.gridEnabled,
        gridSize: gridSize ?? this.gridSize,
        guidesEnabled: guidesEnabled ?? this.guidesEnabled,
        threshold: threshold ?? this.threshold,
      );
}

enum GuideAxis {
  /// A vertical line at x = position.
  vertical,

  /// A horizontal line at y = position.
  horizontal,
}

@immutable
class Guide {
  const Guide(this.axis, this.position);
  final GuideAxis axis;
  final int position;

  @override
  bool operator ==(Object other) =>
      other is Guide && other.axis == axis && other.position == position;

  @override
  int get hashCode => Object.hash(axis, position);

  @override
  String toString() => 'Guide(${axis.name}@$position)';
}

@immutable
class SnapResult {
  const SnapResult(this.dx, this.dy, this.guides);

  /// Correction to add to the raw movement.
  final int dx;
  final int dy;

  /// Guides to display (smart-guide matches only, not grid).
  final List<Guide> guides;
}

/// Snaps a moving box to smart guides (edges/centres of other elements and
/// of the canvas) and, failing that, to the grid.
abstract final class SnapEngine {
  static SnapResult snapMove(
    Frame moving,
    Iterable<Frame> others,
    LabelCanvas canvas,
    SnapSettings settings,
  ) {
    final xs = <int>[0, canvas.width ~/ 2, canvas.width];
    final ys = <int>[0, canvas.height ~/ 2, canvas.height];
    if (settings.guidesEnabled) {
      for (final o in others) {
        xs.addAll([o.left, o.centerX, o.right]);
        ys.addAll([o.top, o.centerY, o.bottom]);
      }
    }
    final x = _axis(
      [moving.left, moving.centerX, moving.right],
      xs,
      settings,
      settings.guidesEnabled,
    );
    final y = _axis(
      [moving.top, moving.centerY, moving.bottom],
      ys,
      settings,
      settings.guidesEnabled,
    );
    final guides = <Guide>[
      for (final p in x.$2) Guide(GuideAxis.vertical, p),
      for (final p in y.$2) Guide(GuideAxis.horizontal, p),
    ];
    return SnapResult(x.$1, y.$1, guides);
  }

  /// Snaps a single coordinate (e.g. a resized edge) on one axis.
  static (int value, Guide? guide) snapValue(
    int value,
    GuideAxis axis,
    Iterable<Frame> others,
    LabelCanvas canvas,
    SnapSettings settings,
  ) {
    final v = axis == GuideAxis.vertical;
    final targets = <int>[
      0,
      (v ? canvas.width : canvas.height) ~/ 2,
      v ? canvas.width : canvas.height,
      if (settings.guidesEnabled)
        for (final o in others)
          ...(v ? [o.left, o.centerX, o.right] : [o.top, o.centerY, o.bottom]),
    ];
    final r = _axis([value], targets, settings, settings.guidesEnabled);
    return (value + r.$1, r.$2.isEmpty ? null : Guide(axis, r.$2.first));
  }

  static (int, List<int>) _axis(
    List<int> candidates,
    List<int> targets,
    SnapSettings s,
    bool useGuides,
  ) {
    int? best;
    if (useGuides) {
      for (final c in candidates) {
        for (final t in targets) {
          final d = t - c;
          if (d.abs() <= s.threshold && (best == null || d.abs() < best.abs())) {
            best = d;
          }
        }
      }
    }
    if (best != null) {
      final hits = <int>{
        for (final c in candidates)
          for (final t in targets)
            if (t - c == best) t,
      }.toList()..sort();
      return (best, hits);
    }
    if (s.gridEnabled && s.gridSize > 0) {
      final c = candidates.first;
      final snapped = (c / s.gridSize).round() * s.gridSize;
      return (snapped - c, const []);
    }
    return (0, const []);
  }
}
