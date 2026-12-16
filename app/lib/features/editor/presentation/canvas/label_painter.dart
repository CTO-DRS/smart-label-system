import 'dart:math' as math;
import 'dart:ui' as ui;

import 'package:flutter/material.dart';
import 'package:sls_core/sls_core.dart';
import 'package:sls_layout/sls_layout.dart';

import '../../../../designsystem/tokens.dart';
import 'element_renderer.dart';
import 'view_transform.dart';

/// Paints [doc]'s visible elements in document space (1 unit = 1 hmm), in z
/// order; with [only], other elements are skipped. Shared by the editor and
/// the print rasterizer so both draw exactly the same thing.
void paintElements(Canvas canvas, LabelDocument doc, ElementRenderer r, {Set<String>? only}) {
  for (final e in doc.paintOrder) {
    if (!e.visible || (only != null && !only.contains(e.id))) continue;
    final f = e.frame;
    canvas.save();
    canvas.translate(f.x + f.width / 2, f.y + f.height / 2);
    if (f.rotation != 0) canvas.rotate(f.rotation * math.pi / 180);
    canvas.translate(-f.width / 2, -f.height / 2);
    r.paint(canvas, e);
    canvas.restore();
  }
}

/// Paints the paper, optional grid, all visible elements and smart guides.
class LabelPainter extends CustomPainter {
  LabelPainter({
    required this.document,
    required this.view,
    required this.showGrid,
    required this.gridSize,
    required this.guides,
    required this.dark,
    this.images = const {},
  });

  final LabelDocument document;
  final ViewTransform view;
  final bool showGrid;
  final int gridSize;
  final List<Guide> guides;
  final bool dark;
  final Map<String, ui.Image> images;

  @override
  void paint(Canvas canvas, Size size) {
    final c = document.canvas;
    final paper = Rect.fromLTWH(
      view.origin.dx,
      view.origin.dy,
      view.len(c.width),
      view.len(c.height),
    );
    final rr = RRect.fromRectAndRadius(paper, Radius.circular(view.len(c.cornerRadius)));
    canvas.drawRRect(
      rr.shift(const Offset(0, 3)),
      Paint()
        ..color = Colors.black.withValues(alpha: 0.18)
        ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 8),
    );
    canvas.drawRRect(rr, Paint()..color = Color(c.background));

    canvas.save();
    canvas.clipRRect(rr);
    if (showGrid) _grid(canvas, paper);
    canvas.translate(view.origin.dx, view.origin.dy);
    canvas.scale(view.scale);
    paintElements(canvas, document, ElementRenderer(images: images));
    canvas.restore();
    _guides(canvas, paper);
  }

  void _grid(Canvas canvas, Rect paper) {
    final step = view.len(gridSize);
    if (step < 6) return; // too dense to be useful
    final p = Paint()
      ..color = SlsColors.gridLight
      ..strokeWidth = 1;
    final major = Paint()
      ..color = SlsColors.gridLight.withValues(alpha: 0.16)
      ..strokeWidth = 1;
    var i = 0;
    for (var x = paper.left; x <= paper.right; x += step, i++) {
      canvas.drawLine(Offset(x, paper.top), Offset(x, paper.bottom), i % 10 == 0 ? major : p);
    }
    i = 0;
    for (var y = paper.top; y <= paper.bottom; y += step, i++) {
      canvas.drawLine(Offset(paper.left, y), Offset(paper.right, y), i % 10 == 0 ? major : p);
    }
  }

  void _guides(Canvas canvas, Rect paper) {
    final p = Paint()
      ..color = SlsColors.guide
      ..strokeWidth = 1;
    for (final g in guides) {
      if (g.axis == GuideAxis.vertical) {
        final x = view.toScreen(g.position, 0).dx;
        canvas.drawLine(Offset(x, paper.top - 12), Offset(x, paper.bottom + 12), p);
      } else {
        final y = view.toScreen(0, g.position).dy;
        canvas.drawLine(Offset(paper.left - 12, y), Offset(paper.right + 12, y), p);
      }
    }
  }

  @override
  bool shouldRepaint(LabelPainter old) =>
      old.document != document ||
      old.view != view ||
      old.showGrid != showGrid ||
      old.gridSize != gridSize ||
      old.guides != guides ||
      old.dark != dark ||
      old.images != images;
}
