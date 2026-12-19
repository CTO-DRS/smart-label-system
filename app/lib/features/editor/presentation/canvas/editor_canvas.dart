import 'package:flutter/gestures.dart';
import 'package:flutter/material.dart';
import 'package:flutter/scheduler.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'package:sls_core/sls_core.dart';
import 'package:sls_layout/sls_layout.dart';

import '../../../../shared/l10n/gen/app_localizations.dart';
import '../../application/editor_controller.dart';
import '../../domain/interaction.dart';
import '../panels/inspector_kinds.dart' show elementError;
import 'asset_images.dart';
import 'canvas_view_controller.dart';
import 'inline_text_editor.dart';
import 'canvas_semantics.dart';
import 'label_painter.dart';
import 'selection_overlay.dart';
import 'view_transform.dart';

enum _Mode { none, move, pan, zoom, marquee }

/// Interactive label canvas: zoom/pan (wheel, pinch, touch drag on empty
/// space; mouse drag with Space or Alt held), tap to select, mouse drag on
/// empty space for box selection, drag to move with snapping, handles to
/// resize/rotate, double tap on a text to edit it in place.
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
  Offset? _marqueeA, _marqueeB;

  /// Where the pointer went down; scale gestures only start after the touch
  /// slop, so the box selection must start here, not at the start event.
  Offset? _down;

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

  bool get _panKeyHeld {
    final keys = HardwareKeyboard.instance.logicalKeysPressed;
    return keys.contains(LogicalKeyboardKey.space) || HardwareKeyboard.instance.isAltPressed;
  }

  void _onScaleStart(ScaleStartDetails d, ViewTransform v) {
    _startView = v;
    _startFocal = d.localFocalPoint;
    if (d.pointerCount >= 2) {
      _mode = _Mode.zoom;
      return;
    }
    final origin = _down ?? d.localFocalPoint;
    final (x, y) = v.toDoc(origin);
    final s = ref.read(editorControllerProvider(widget.designId));
    final doc = s.document;
    final onEmpty = doc == null || hitTest(doc, x, y, tolerance: 6 / v.scale) == null;
    if (onEmpty && d.kind == PointerDeviceKind.mouse && !_panKeyHeld) {
      if (!_additive) _ctrl.clearSelection();
      setState(() {
        _marqueeA = origin;
        _marqueeB = d.localFocalPoint;
      });
      _mode = _Mode.marquee;
      return;
    }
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
      case _Mode.marquee:
        setState(() => _marqueeB = d.localFocalPoint);
      case _Mode.none:
        break;
    }
  }

  void _onScaleEnd(ViewTransform v) {
    if (_mode == _Mode.move) _ctrl.endGesture();
    final a = _marqueeA, b = _marqueeB;
    final doc = ref.read(editorControllerProvider(widget.designId)).document;
    if (_mode == _Mode.marquee && a != null && b != null && doc != null) {
      if ((a - b).distance > 3) {
        final (x0, y0) = v.toDoc(a);
        final (x1, y1) = v.toDoc(b);
        final ids = elementsInRect(doc, x0, y0, x1, y1);
        if (ids.isNotEmpty) _ctrl.select(ids, additive: _additive);
      }
      setState(() => _marqueeA = _marqueeB = null);
    }
    _mode = _Mode.none;
  }

  void _onTapUp(TapUpDetails d, ViewTransform v) {
    final (x, y) = v.toDoc(d.localPosition);
    final hit = _ctrl.selectAt(x, y, additive: _additive, tolerance: 6 / v.scale);
    final edit = ref.read(inlineEditProvider(widget.designId).notifier);
    if (edit.isSecondTap(hit?.id, SchedulerBinding.instance.currentSystemFrameTimeStamp) &&
        hit is TextElement &&
        !hit.locked) {
      edit.start(hit.id);
    }
  }

  void _commitText(TextElement e, String text) {
    ref.read(inlineEditProvider(widget.designId).notifier).stop();
    final doc = ref.read(editorControllerProvider(widget.designId)).document;
    if (doc == null || text == e.text) return;
    final next = e.copyWith(text: text);
    if (elementError(doc, next) != null) {
      final l = AppLocalizations.of(context);
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(l.invalidValue)));
      return;
    }
    _ctrl.run(UpdateElements([next]));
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
        final editId = ref.watch(inlineEditProvider(widget.designId));
        final editEl = editId == null ? null : doc.elementById(editId);
        final editing = editEl is TextElement ? editEl : null;
        final c = Theme.of(context).colorScheme;
        return ClipRect(
          child: Stack(
            children: [
              Positioned.fill(
                child: Listener(
                  onPointerSignal: (e) => _onPointerSignal(e, v),
                  onPointerDown: (e) => _down = e.localPosition,
                  child: GestureDetector(
                    behavior: HitTestBehavior.opaque,
                    onTapUp: (d) => _onTapUp(d, v),
                    onScaleStart: (d) => _onScaleStart(d, v),
                    onScaleUpdate: (d) => _onScaleUpdate(d, v),
                    onScaleEnd: (_) => _onScaleEnd(v),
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
                child: CanvasSemantics(
                  document: doc,
                  view: v,
                  selectedIds: {for (final e in selected) e.id},
                  onSelect: (id) => _ctrl.select([id]),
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
              if (_marqueeA != null && _marqueeB != null)
                Positioned.fromRect(
                  rect: Rect.fromPoints(_marqueeA!, _marqueeB!),
                  child: IgnorePointer(
                    child: DecoratedBox(
                      key: const Key('marquee'),
                      decoration: BoxDecoration(
                        color: c.primary.withValues(alpha: 0.10),
                        border: Border.all(color: c.primary),
                      ),
                    ),
                  ),
                ),
              if (editing != null)
                InlineTextEditor(
                  key: ValueKey('inline-${editing.id}'),
                  element: editing,
                  rect: Rect.fromPoints(
                    v.toScreen(editing.frame.left, editing.frame.top),
                    v.toScreen(editing.frame.right, editing.frame.bottom),
                  ),
                  fontPx: editing.style.fontSizePt * hmmPerPoint * v.scale,
                  onCommit: (t) => _commitText(editing, t),
                  onCancel: ref.read(inlineEditProvider(widget.designId).notifier).stop,
                ),
            ],
          ),
        );
      },
    );
  }
}
