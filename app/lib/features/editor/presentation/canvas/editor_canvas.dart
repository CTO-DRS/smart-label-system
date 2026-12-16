import 'package:flutter/gestures.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../application/editor_controller.dart';
import 'asset_images.dart';
import 'canvas_view_controller.dart';
import 'label_painter.dart';
import 'selection_overlay.dart';
import 'view_transform.dart';

enum _Mode { none, move, pan, zoom }

/// Interactive label canvas: zoom/pan (wheel, pinch, drag on empty space),
/// tap to select, drag to move with snapping, handles to resize/rotate.
class EditorCanvas extends ConsumerStatefulWidget {
  const EditorCanvas({super.key, required this.designId, required this.view});
  final String designId;
  final CanvasViewController view;

  @override
  ConsumerState<EditorCanvas> createState() => _EditorCanvasState();
}

class _EditorCanvasState extends ConsumerState<EditorCanvas> {
  _Mode _mode = _Mode.none;
  ViewTransform? _startView;
  Offset _startFocal = Offset.zero;

  EditorController get _ctrl => ref.read(editorControllerProvider(widget.designId).notifier);

  @override
  void initState() {
    super.initState();
    widget.view.addListener(_onView);
  }

  @override
  void dispose() {
    widget.view.removeListener(_onView);
    super.dispose();
  }

  void _onView() => setState(() {});

  bool get _additive =>
      HardwareKeyboard.instance.isShiftPressed || HardwareKeyboard.instance.isControlPressed;

  Offset _toLocal(Offset global) {
    final box = context.findRenderObject() as RenderBox?;
    return box?.globalToLocal(global) ?? global;
  }

  void _onScaleStart(ScaleStartDetails d, ViewTransform v) {
    _startView = v;
    _startFocal = d.localFocalPoint;
    if (d.pointerCount >= 2) {
      _mode = _Mode.zoom;
      return;
    }
    final (x, y) = v.toDoc(d.localFocalPoint);
    final s = ref.read(editorControllerProvider(widget.designId));
    final hit = _ctrl.selectAt(x, y, additive: false, tolerance: 6 / v.scale);
    if (hit != null && !hit.locked && s.document != null) {
      _ctrl.beginMove();
      _mode = _Mode.move;
    } else {
      _mode = _Mode.pan;
    }
  }

  void _onScaleUpdate(ScaleUpdateDetails d, ViewTransform v) {
    switch (_mode) {
      case _Mode.move:
        _ctrl.updateMove(d.focalPointDelta.dx / v.scale, d.focalPointDelta.dy / v.scale);
      case _Mode.pan:
        widget.view.set(v.pan(d.focalPointDelta));
      case _Mode.zoom:
        final start = _startView ?? v;
        widget.view.set(start.zoomAt(_startFocal, d.scale).pan(d.localFocalPoint - _startFocal));
      case _Mode.none:
        break;
    }
  }

  void _onScaleEnd() {
    if (_mode == _Mode.move) _ctrl.endGesture();
    _mode = _Mode.none;
  }

  void _onPointerSignal(PointerSignalEvent e, ViewTransform v) {
    if (e is! PointerScrollEvent) return;
    if (HardwareKeyboard.instance.isControlPressed) {
      widget.view.zoomBy(e.scrollDelta.dy < 0 ? 1.1 : 1 / 1.1, e.localPosition);
    } else {
      final delta = HardwareKeyboard.instance.isShiftPressed
          ? Offset(-e.scrollDelta.dy, 0)
          : -e.scrollDelta;
      widget.view.set(v.pan(delta));
    }
  }

  @override
  Widget build(BuildContext context) {
    final s = ref.watch(editorControllerProvider(widget.designId));
    final doc = s.document;
    if (doc == null) return const SizedBox.shrink();
    final images = ref.watch(assetImagesProvider(assetKey(doc))).value ?? const {};
    final dark = Theme.of(context).brightness == Brightness.dark;
    return LayoutBuilder(
      builder: (context, box) {
        widget.view.attach(box.biggest, doc.canvas.width, doc.canvas.height);
        final v = widget.view.view!;
        final selected = s.editor!.selectedElements;
        return ClipRect(
          child: Stack(
            children: [
              Positioned.fill(
                child: Listener(
                  onPointerSignal: (e) => _onPointerSignal(e, v),
                  child: GestureDetector(
                    behavior: HitTestBehavior.opaque,
                    onTapUp: (d) {
                      final (x, y) = v.toDoc(d.localPosition);
                      _ctrl.selectAt(x, y, additive: _additive, tolerance: 6 / v.scale);
                    },
                    onScaleStart: (d) => _onScaleStart(d, v),
                    onScaleUpdate: (d) => _onScaleUpdate(d, v),
                    onScaleEnd: (_) => _onScaleEnd(),
                    child: CustomPaint(
                      key: const Key('label-canvas'),
                      painter: LabelPainter(
                        document: doc,
                        view: v,
                        showGrid: s.showGrid,
                        gridSize: s.snap.gridSize,
                        guides: s.guides,
                        dark: dark,
                        images: images,
                      ),
                    ),
                  ),
                ),
              ),
              Positioned.fill(
                child: ElementSelectionOverlay(
                  selected: selected,
                  view: v,
                  toLocal: _toLocal,
                  onResizeStart: _ctrl.beginResize,
                  onResize: (id, h, dx, dy, keep) =>
                      _ctrl.updateResize(id, h, dx, dy, keepAspect: keep),
                  onRotate: _ctrl.rotateTo,
                  onGestureEnd: _ctrl.endGesture,
                ),
              ),
            ],
          ),
        );
      },
    );
  }
}
