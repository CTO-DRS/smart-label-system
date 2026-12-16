import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:sls_core/sls_core.dart';
import 'package:sls_layout/sls_layout.dart';

import '../../../../designsystem/tokens.dart';
import '../../domain/interaction.dart';
import 'view_transform.dart';

/// Draws selection outlines and, for a single unlocked element, the eight
/// resize handles and the rotate handle.
class ElementSelectionOverlay extends StatelessWidget {
  const ElementSelectionOverlay({
    super.key,
    required this.selected,
    required this.view,
    required this.onResizeStart,
    required this.onResize,
    required this.onRotate,
    required this.onGestureEnd,
    required this.toLocal,
  });

  final List<LabelElement> selected;
  final ViewTransform view;
  final void Function(String id) onResizeStart;
  final void Function(String id, ResizeHandle h, double dxHmm, double dyHmm, bool keepAspect)
  onResize;
  final void Function(String id, double degrees) onRotate;
  final VoidCallback onGestureEnd;
  final Offset Function(Offset global) toLocal;

  static const double _hit = 28;
  static const double _dot = 10;

  @override
  Widget build(BuildContext context) {
    final children = <Widget>[
      Positioned.fill(
        child: IgnorePointer(child: CustomPaint(painter: _OutlinePainter(selected, view))),
      ),
    ];
    if (selected.length == 1 && !selected.first.locked) {
      final e = selected.first;
      final f = e.frame;
      final isLine = e is LineElement;
      for (final h in ResizeHandle.values) {
        if (isLine && !_lineHandle(f, h)) continue;
        final (lx, ly) = _handleLocal(f, h);
        final (wx, wy) = localToWorld(f, lx, ly);
        children.add(
          _handle(view.toScreen(wx, wy), _cursor(h), (start, now) {
            final d = now - start;
            final shift = HardwareKeyboard.instance.isShiftPressed;
            onResize(e.id, h, d.dx / view.scale, d.dy / view.scale, shift);
          }, () => onResizeStart(e.id)),
        );
      }
      if (!isLine) {
        final (rx, ry) = localToWorld(f, f.x + f.width / 2, f.y - 24 / view.scale);
        children.add(
          _handle(
            view.toScreen(rx, ry),
            SystemMouseCursors.grab,
            (start, now) {
              final (px, py) = view.toDoc(toLocal(now));
              final step = HardwareKeyboard.instance.isShiftPressed ? null : 15.0;
              onRotate(e.id, angleTo(f, px, py, step: step));
            },
            () {},
            round: true,
          ),
        );
      }
    }
    return Stack(clipBehavior: Clip.none, children: children);
  }

  static bool _lineHandle(Frame f, ResizeHandle h) {
    if (f.height == 0) return h == ResizeHandle.left || h == ResizeHandle.right;
    if (f.width == 0) return h == ResizeHandle.top || h == ResizeHandle.bottom;
    return h == ResizeHandle.topLeft || h == ResizeHandle.bottomRight;
  }

  static (double, double) _handleLocal(Frame f, ResizeHandle h) {
    final x = h.movesLeft
        ? f.left.toDouble()
        : (h.movesRight ? f.right.toDouble() : f.x + f.width / 2);
    final y = h.movesTop
        ? f.top.toDouble()
        : (h.movesBottom ? f.bottom.toDouble() : f.y + f.height / 2);
    return (x, y);
  }

  static MouseCursor _cursor(ResizeHandle h) => switch (h) {
    ResizeHandle.topLeft || ResizeHandle.bottomRight => SystemMouseCursors.resizeUpLeftDownRight,
    ResizeHandle.topRight || ResizeHandle.bottomLeft => SystemMouseCursors.resizeUpRightDownLeft,
    ResizeHandle.left || ResizeHandle.right => SystemMouseCursors.resizeLeftRight,
    ResizeHandle.top || ResizeHandle.bottom => SystemMouseCursors.resizeUpDown,
  };

  Widget _handle(
    Offset at,
    MouseCursor cursor,
    void Function(Offset startGlobal, Offset nowGlobal) onDrag,
    VoidCallback onStart, {
    bool round = false,
  }) {
    Offset? start;
    return Positioned(
      left: at.dx - _hit / 2,
      top: at.dy - _hit / 2,
      width: _hit,
      height: _hit,
      child: MouseRegion(
        cursor: cursor,
        child: GestureDetector(
          behavior: HitTestBehavior.opaque,
          onPanStart: (d) {
            start = d.globalPosition;
            onStart();
          },
          onPanUpdate: (d) => onDrag(start ?? d.globalPosition, d.globalPosition),
          onPanEnd: (_) => onGestureEnd(),
          onPanCancel: onGestureEnd,
          child: Center(
            child: Container(
              width: _dot,
              height: _dot,
              decoration: BoxDecoration(
                color: Colors.white,
                shape: round ? BoxShape.circle : BoxShape.rectangle,
                border: Border.all(color: SlsColors.selection, width: 1.5),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _OutlinePainter extends CustomPainter {
  _OutlinePainter(this.selected, this.view);
  final List<LabelElement> selected;
  final ViewTransform view;

  @override
  void paint(Canvas canvas, Size size) {
    final p = Paint()
      ..color = SlsColors.selection
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1.5;
    for (final e in selected) {
      final f = e.frame;
      final corners = [
        localToWorld(f, f.left.toDouble(), f.top.toDouble()),
        localToWorld(f, f.right.toDouble(), f.top.toDouble()),
        localToWorld(f, f.right.toDouble(), f.bottom.toDouble()),
        localToWorld(f, f.left.toDouble(), f.bottom.toDouble()),
      ].map((c) => view.toScreen(c.$1, c.$2)).toList();
      final path = Path()..addPolygon(corners, true);
      canvas.drawPath(path, p..color = e.locked ? Colors.orange : SlsColors.selection);
    }
  }

  @override
  bool shouldRepaint(_OutlinePainter old) => old.selected != selected || old.view != view;
}
