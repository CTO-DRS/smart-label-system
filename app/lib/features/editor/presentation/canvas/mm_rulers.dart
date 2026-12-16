import 'package:flutter/material.dart';
import 'package:sls_core/sls_core.dart';

import '../../../../designsystem/tokens.dart';
import 'canvas_view_controller.dart';
import 'view_transform.dart';

/// Millimetre rulers along the top and left edges of the canvas area. They
/// follow zoom/pan, start at 0 on the label's corner and highlight the
/// selection's extent. Place over the canvas in the same Stack.
class MmRulers extends StatelessWidget {
  const MmRulers({
    super.key,
    required this.view,
    required this.canvasWidth,
    required this.canvasHeight,
    this.selection,
  });
  final CanvasViewController view;
  final int canvasWidth, canvasHeight;
  final Frame? selection;

  static const double thickness = 22;

  @override
  Widget build(BuildContext context) {
    final c = Theme.of(context).colorScheme;
    return IgnorePointer(
      child: Directionality(
        textDirection: TextDirection.ltr,
        child: ListenableBuilder(
          listenable: view,
          builder: (_, _) => LayoutBuilder(
            builder: (_, box) {
              // Before the canvas has laid out once, use the same initial fit.
              final v = view.view ?? ViewTransform.fit(canvasWidth, canvasHeight, box.biggest);
              return CustomPaint(
                key: const Key('mm-rulers'),
                size: box.biggest,
                painter: RulerPainter(
                  view: v,
                  w: canvasWidth,
                  h: canvasHeight,
                  selection: selection,
                  bg: c.surfaceContainer.withValues(alpha: 0.94),
                  fg: c.onSurfaceVariant,
                  accent: c.primary,
                ),
              );
            },
          ),
        ),
      ),
    );
  }
}

/// Picks (major, minor) tick steps in mm for a zoom of [pxPerMm].
(int, int) rulerSteps(double pxPerMm) {
  for (final major in const [1, 2, 5, 10, 20, 50, 100]) {
    if (major * pxPerMm >= 48) {
      final minor = major == 1 ? 1 : (major % 5 == 0 ? major ~/ 5 : major ~/ 2);
      return (major, minor * pxPerMm >= 5 ? minor : major);
    }
  }
  return (100, 100);
}

class RulerPainter extends CustomPainter {
  RulerPainter({
    required this.view,
    required this.w,
    required this.h,
    required this.bg,
    required this.fg,
    required this.accent,
    this.selection,
  });
  final ViewTransform view;
  final int w, h;
  final Frame? selection;
  final Color bg, fg, accent;

  static const t = MmRulers.thickness;

  @override
  void paint(Canvas canvas, Size size) {
    final pxPerMm = view.scale * 100;
    final (major, minor) = rulerSteps(pxPerMm);
    final fill = Paint()..color = bg;
    canvas.drawRect(Rect.fromLTWH(0, 0, size.width, t), fill);
    canvas.drawRect(Rect.fromLTWH(0, 0, t, size.height), fill);
    final sel = selection;
    if (sel != null) {
      final band = Paint()..color = accent.withValues(alpha: 0.25);
      final a = view.toScreen(sel.x, sel.y), b = view.toScreen(sel.right, sel.bottom);
      canvas.drawRect(Rect.fromLTRB(a.dx, 0, b.dx, t), band);
      canvas.drawRect(Rect.fromLTRB(0, a.dy, t, b.dy), band);
    }
    final tick = Paint()
      ..color = fg
      ..strokeWidth = 1;
    final labelStyle = TextStyle(color: fg, fontSize: 9, fontFamily: 'IBMPlexSansArabic');
    void label(String s, Offset at, {bool vertical = false}) {
      final tp = TextPainter(
        text: TextSpan(text: s, style: labelStyle),
        textDirection: TextDirection.ltr,
      )..layout();
      canvas.save();
      canvas.translate(at.dx, at.dy);
      if (vertical) canvas.rotate(-1.5707963);
      tp.paint(canvas, Offset.zero);
      canvas.restore();
    }

    for (var mm = 0; mm * 100 <= w; mm += minor) {
      final x = view.toScreen(mm * 100, 0).dx;
      if (x < t || x > size.width) continue;
      final isMajor = mm % major == 0;
      canvas.drawLine(Offset(x, t), Offset(x, t - (isMajor ? 9 : 4)), tick);
      if (isMajor) label('$mm', Offset(x + 2, 1));
    }
    for (var mm = 0; mm * 100 <= h; mm += minor) {
      final y = view.toScreen(0, mm * 100).dy;
      if (y < t || y > size.height) continue;
      final isMajor = mm % major == 0;
      canvas.drawLine(Offset(t, y), Offset(t - (isMajor ? 9 : 4), y), tick);
      if (isMajor) label('$mm', Offset(1, y - 2), vertical: true);
    }
    final edge = Paint()..color = fg.withValues(alpha: 0.35);
    canvas.drawLine(Offset(0, t), Offset(size.width, t), edge);
    canvas.drawLine(Offset(t, 0), Offset(t, size.height), edge);
    canvas.drawRect(const Rect.fromLTWH(0, 0, t, t), Paint()..color = bg);
  }

  @override
  bool shouldRepaint(RulerPainter o) =>
      o.view != view || o.w != w || o.h != h || o.selection != selection || o.bg != bg;
}

/// Space the rulers take, so the fitted canvas is not hidden under them.
const double rulerInset = MmRulers.thickness + SlsSpace.xs;
