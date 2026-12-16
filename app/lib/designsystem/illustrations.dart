import 'package:flutter/material.dart';

import '../core/theme/tokens.dart';

/// Vector empty-state illustration: an empty paper strip with a dashed label
/// outline and a spark, drawn in theme colours (no image assets).
class EmptyIllustration extends StatelessWidget {
  const EmptyIllustration({super.key, this.size = 140});
  final double size;
  @override
  Widget build(BuildContext context) => ExcludeSemantics(
    child: CustomPaint(
      size: Size(size, size * 0.8),
      painter: _EmptyPainter(Theme.of(context).colorScheme),
    ),
  );
}

class _EmptyPainter extends CustomPainter {
  _EmptyPainter(this.c);
  final ColorScheme c;

  @override
  void paint(Canvas canvas, Size s) {
    final strip = RRect.fromRectAndRadius(
      Rect.fromLTWH(s.width * 0.18, s.height * 0.12, s.width * 0.64, s.height * 0.78),
      const Radius.circular(10),
    );
    canvas.drawRRect(
      strip.shift(const Offset(0, 6)),
      Paint()..color = c.shadow.withValues(alpha: 0.12),
    );
    canvas.drawRRect(strip, Paint()..color = SlsColors.paper);
    final inner = strip.deflate(14);
    final dash = Paint()
      ..color = c.outline
      ..style = PaintingStyle.stroke
      ..strokeWidth = 2;
    final path = Path()..addRRect(inner);
    for (final m in path.computeMetrics()) {
      for (var d = 0.0; d < m.length; d += 10) {
        canvas.drawPath(m.extractPath(d, d + 5), dash);
      }
    }
    final bar = Paint()..color = c.outlineVariant;
    for (var i = 0; i < 7; i++) {
      final x = inner.left + 12 + i * (inner.width - 24) / 7;
      canvas.drawRect(Rect.fromLTWH(x, inner.bottom - 28, i.isEven ? 3 : 5, 16), bar);
    }
    final spark = Path();
    final cx = strip.right - 4, cy = strip.top + 4, r = s.width * 0.11;
    spark
      ..moveTo(cx, cy - r)
      ..quadraticBezierTo(cx, cy, cx + r, cy)
      ..quadraticBezierTo(cx, cy, cx, cy + r)
      ..quadraticBezierTo(cx, cy, cx - r, cy)
      ..quadraticBezierTo(cx, cy, cx, cy - r);
    canvas.drawPath(
      spark,
      Paint()
        ..shader = SlsGradients.accent.createShader(
          Rect.fromCircle(center: Offset(cx, cy), radius: r),
          textDirection: TextDirection.ltr,
        ),
    );
  }

  @override
  bool shouldRepaint(_EmptyPainter old) => old.c != c;
}
