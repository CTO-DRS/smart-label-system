import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:sls_core/sls_core.dart';

import '../core/theme/tokens.dart';
import '../features/editor/presentation/canvas/label_painter.dart';
import '../features/editor/presentation/canvas/view_transform.dart';

/// A real rendering of [document] (same painter as the editor and the print
/// rasterizer) on warm thermal paper.
class LabelPreview extends StatelessWidget {
  const LabelPreview({super.key, required this.document, this.padding = 8, this.semanticLabel});
  final LabelDocument document;
  final double padding;
  final String? semanticLabel;

  static LabelDocument onPaper(LabelDocument d) => d.canvas.background == 0xFFFFFFFF
      ? d.copyWith(canvas: d.canvas.copyWith(background: SlsColors.paper.toARGB32()))
      : d;

  @override
  Widget build(BuildContext context) {
    final doc = onPaper(document);
    return Semantics(
      label: semanticLabel ?? document.name,
      image: true,
      child: LayoutBuilder(
        builder: (_, box) => CustomPaint(
          size: box.biggest,
          painter: LabelPainter(
            document: doc,
            view: ViewTransform.fit(
              doc.canvas.width,
              doc.canvas.height,
              box.biggest,
              padding: padding,
            ),
            showGrid: false,
            gridSize: 100,
            guides: const [],
            dark: false,
          ),
        ),
      ),
    );
  }
}

/// The hero object: a label coming off a thermal paper roll, slightly
/// tilted. Tilt animates in on first build unless motion is reduced.
class PaperRollPreview extends StatelessWidget {
  const PaperRollPreview({super.key, this.document, this.tilt = -0.07, this.height = 200});
  final LabelDocument? document;
  final double tilt;
  final double height;

  @override
  Widget build(BuildContext context) {
    final motion = SlsMotion.of(context);
    final doc = document;
    final ratio = doc == null ? 2.0 : (doc.canvas.width / doc.canvas.height).clamp(0.6, 3.0);
    return SizedBox(
      height: height,
      child: TweenAnimationBuilder<double>(
        tween: Tween(begin: motion.reduced ? tilt : 0, end: tilt),
        duration: motion.slow,
        curve: SlsCurves.emphasized,
        builder: (_, a, child) => Transform.rotate(angle: a, child: child),
        child: LayoutBuilder(
          builder: (_, box) {
            final stripW = math.min(box.maxWidth * 0.9, (height - 52) * ratio + 24);
            return Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                CustomPaint(size: Size(stripW + 30, 26), painter: _RollPainter()),
                Container(
                  width: stripW,
                  padding: const EdgeInsets.fromLTRB(12, 6, 12, 10),
                  decoration: BoxDecoration(
                    color: SlsColors.paper,
                    borderRadius: const BorderRadius.vertical(bottom: Radius.circular(6)),
                    boxShadow: SlsElevation.high(Colors.black),
                  ),
                  child: AspectRatio(
                    aspectRatio: ratio,
                    child: doc == null
                        ? const _BlankLabel()
                        : DecoratedBox(
                            decoration: BoxDecoration(
                              border: Border.all(color: SlsColors.paperEdge),
                              borderRadius: BorderRadius.circular(4),
                            ),
                            child: LabelPreview(document: doc, padding: 2),
                          ),
                  ),
                ),
                CustomPaint(size: Size(stripW, 10), painter: _TearPainter()),
              ],
            );
          },
        ),
      ),
    );
  }
}

class _BlankLabel extends StatelessWidget {
  const _BlankLabel();
  @override
  Widget build(BuildContext context) => DecoratedBox(
    decoration: BoxDecoration(
      border: Border.all(color: SlsColors.paperEdge, width: 1.5),
      borderRadius: BorderRadius.circular(4),
    ),
    child: const Center(child: Icon(Icons.auto_awesome, color: Color(0xFF9AA39A), size: 28)),
  );
}

/// The paper roll seen edge-on: a cylinder with a highlight.
class _RollPainter extends CustomPainter {
  @override
  void paint(Canvas c, Size s) {
    final r = RRect.fromRectAndRadius(Offset.zero & s, Radius.circular(s.height / 2));
    c.drawRRect(
      r,
      Paint()
        ..shader = const LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: [Color(0xFFFFFFFF), SlsColors.paper, Color(0xFFCFC8B6)],
        ).createShader(Offset.zero & s),
    );
    c.drawRRect(
      r,
      Paint()
        ..style = PaintingStyle.stroke
        ..color = const Color(0x33000000),
    );
    final core = Rect.fromCenter(
      center: Offset(s.width - s.height / 2, s.height / 2),
      width: s.height * 0.5,
      height: s.height * 0.5,
    );
    c.drawOval(core, Paint()..color = const Color(0xFF8F8670));
  }

  @override
  bool shouldRepaint(_RollPainter old) => false;
}

/// Zig-zag tear edge under the label.
class _TearPainter extends CustomPainter {
  @override
  void paint(Canvas c, Size s) {
    final p = Path()..moveTo(0, 0);
    const step = 8.0;
    var x = 0.0;
    var down = true;
    while (x < s.width) {
      x = math.min(x + step / 2, s.width);
      p.lineTo(x, down ? s.height * 0.8 : 0);
      down = !down;
    }
    p
      ..lineTo(s.width, 0)
      ..close();
    c.drawPath(p, Paint()..color = SlsColors.paper);
  }

  @override
  bool shouldRepaint(_TearPainter old) => false;
}
