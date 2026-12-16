import 'package:flutter/widgets.dart';

import 'view_transform.dart';

/// Owns the zoom/pan state of the editor canvas so toolbars and shortcuts
/// can drive it.
class CanvasViewController extends ChangeNotifier {
  ViewTransform? _view;
  Size _viewport = Size.zero;
  (int, int)? _canvasSize;

  ViewTransform? get view => _view;
  double get zoomPercent =>
      _fitScale == null || _view == null ? 100 : _view!.scale / _fitScale! * 100;
  double? _fitScale;

  /// Called by the canvas on layout. Re-fits when the viewport or label size
  /// changes for the first time.
  void attach(Size viewport, int w, int h) {
    final sizeChanged = _canvasSize != (w, h);
    if (_view == null || sizeChanged) {
      _viewport = viewport;
      _canvasSize = (w, h);
      final fit = ViewTransform.fit(w, h, viewport);
      _fitScale = fit.scale;
      _view = fit;
      return;
    }
    if (viewport != _viewport) {
      // keep the canvas centred on resize
      final delta = Offset(
        (viewport.width - _viewport.width) / 2,
        (viewport.height - _viewport.height) / 2,
      );
      _viewport = viewport;
      _view = _view!.pan(delta);
    }
  }

  void set(ViewTransform v) {
    _view = v;
    notifyListeners();
  }

  void zoomBy(double factor, [Offset? focal]) {
    final v = _view;
    if (v == null) return;
    set(
      v.zoomAt(
        focal ?? _viewport.center(Offset.zero),
        factor,
        min: (_fitScale ?? v.scale) * 0.2,
        max: (_fitScale ?? v.scale) * 12,
      ),
    );
  }

  void fit() {
    final s = _canvasSize;
    if (s == null) return;
    final f = ViewTransform.fit(s.$1, s.$2, _viewport);
    _fitScale = f.scale;
    set(f);
  }
}
