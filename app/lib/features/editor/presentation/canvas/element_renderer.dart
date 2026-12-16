import 'dart:math' as math;
import 'dart:ui' as ui;

import 'package:flutter/material.dart';
import 'package:sls_core/sls_core.dart';

/// Draws one element in *document* space (canvas already scaled so that
/// 1 unit = 1 hmm and translated to the element's frame origin).
///
/// Barcodes and QR codes are drawn as clearly approximate previews (bars
/// derived from the data, QR finder patterns). Real symbol encoding is part
/// of the Phase 2 rasterizer and is NOT implemented here.
class ElementRenderer {
  const ElementRenderer({this.images = const {}});
  final Map<String, ui.Image> images;

  static const double hmmPerPt = 2540 / 72;

  void paint(Canvas c, LabelElement e) {
    final f = e.frame;
    final w = f.width.toDouble(), h = f.height.toDouble();
    final s = e.style;
    final stroke = Paint()
      ..color = Color(s.strokeColor)
      ..style = PaintingStyle.stroke
      ..strokeWidth = s.strokeWidth.toDouble();
    final fill = s.fillColor == null ? null : (Paint()..color = Color(s.fillColor!));
    switch (e) {
      case TextElement():
        _text(c, e, w, h);
      case RectElement(:final cornerRadius):
        final rr = RRect.fromRectAndRadius(
          Rect.fromLTWH(0, 0, w, h),
          Radius.circular(cornerRadius.toDouble()),
        );
        if (fill != null) c.drawRRect(rr, fill);
        if (s.strokeWidth > 0) c.drawRRect(rr, stroke);
      case EllipseElement():
        final r = Rect.fromLTWH(0, 0, w, h);
        if (fill != null) c.drawOval(r, fill);
        if (s.strokeWidth > 0) c.drawOval(r, stroke);
      case LineElement():
        c.drawLine(Offset.zero, Offset(w, h), stroke..strokeCap = StrokeCap.butt);
      case BarcodeElement():
        _barcode(c, e, w, h);
      case QrElement():
        _qr(c, e, w, h);
      case ImageElement(:final assetId, :final fit):
        _image(c, images[assetId], fit, w, h);
    }
  }

  static TextDirection directionFor(String text, TextDir d) {
    if (d == TextDir.rtl) return TextDirection.rtl;
    if (d == TextDir.ltr) return TextDirection.ltr;
    for (final r in text.runes) {
      if ((r >= 0x0590 && r <= 0x08FF) || (r >= 0xFB1D && r <= 0xFEFC)) return TextDirection.rtl;
      if ((r >= 0x41 && r <= 0x5A) || (r >= 0x61 && r <= 0x7A)) return TextDirection.ltr;
    }
    return TextDirection.ltr;
  }

  void _text(Canvas c, TextElement e, double w, double h) {
    final s = e.style;
    final dir = directionFor(e.text, s.direction);
    final tp = TextPainter(
      text: TextSpan(
        text: e.text,
        style: TextStyle(
          color: Color(s.strokeColor),
          fontSize: s.fontSizePt * hmmPerPt,
          fontWeight: s.bold ? FontWeight.bold : FontWeight.normal,
          fontStyle: s.italic ? FontStyle.italic : FontStyle.normal,
          fontFamily: s.fontFamily,
          height: 1.15,
        ),
      ),
      textDirection: dir,
      textAlign: switch (s.align) {
        TextAlignment.start => TextAlign.start,
        TextAlignment.center => TextAlign.center,
        TextAlignment.end => TextAlign.end,
      },
      maxLines: e.maxLines,
      ellipsis: e.maxLines == null ? null : '…',
    )..layout(minWidth: w, maxWidth: math.max(w, 1));
    c.save();
    c.clipRect(Rect.fromLTWH(0, 0, w, h));
    tp.paint(c, Offset(0, math.max(0, (h - tp.height) / 2)));
    c.restore();
    tp.dispose();
  }

  void _barcode(Canvas c, BarcodeElement e, double w, double h) {
    final black = Paint()..color = Color(e.style.strokeColor);
    final textH = e.showText ? math.min(h * 0.25, 350.0) : 0.0;
    final barsH = h - textH;
    // Deterministic pseudo-bars from the data (preview only).
    final seed = e.data.codeUnits.fold<int>(7, (a, b) => (a * 31 + b) & 0x7fffffff);
    final rnd = math.Random(seed);
    final modules = <int>[];
    var total = 0;
    while (total < 95) {
      final m = 1 + rnd.nextInt(3);
      modules.add(m);
      total += m;
    }
    final unit = w / total;
    var x = 0.0;
    for (var i = 0; i < modules.length; i++) {
      final mw = modules[i] * unit;
      if (i.isEven) c.drawRect(Rect.fromLTWH(x, 0, mw, barsH), black);
      x += mw;
    }
    if (e.showText && textH > 0) {
      final tp = TextPainter(
        text: TextSpan(
          text: e.data,
          style: TextStyle(color: black.color, fontSize: textH * 0.8),
        ),
        textDirection: TextDirection.ltr,
        maxLines: 1,
        ellipsis: '…',
      )..layout(maxWidth: w);
      tp.paint(c, Offset((w - tp.width) / 2, barsH + (textH - tp.height) / 2));
      tp.dispose();
    }
  }

  void _qr(Canvas c, QrElement e, double w, double h) {
    final side = math.min(w, h);
    final black = Paint()..color = Color(e.style.strokeColor);
    const n = 25;
    final m = side / n;
    void finder(double ox, double oy) {
      c.drawRect(Rect.fromLTWH(ox, oy, 7 * m, 7 * m), black);
      c.drawRect(Rect.fromLTWH(ox + m, oy + m, 5 * m, 5 * m), Paint()..color = Colors.white);
      c.drawRect(Rect.fromLTWH(ox + 2 * m, oy + 2 * m, 3 * m, 3 * m), black);
    }

    finder(0, 0);
    finder((n - 7) * m, 0);
    finder(0, (n - 7) * m);
    final rnd = math.Random(e.data.hashCode);
    for (var y = 0; y < n; y++) {
      for (var x = 0; x < n; x++) {
        final inFinder = (x < 8 && y < 8) || (x >= n - 8 && y < 8) || (x < 8 && y >= n - 8);
        if (!inFinder && rnd.nextBool()) c.drawRect(Rect.fromLTWH(x * m, y * m, m, m), black);
      }
    }
  }

  void _image(Canvas c, ui.Image? img, ImageFit fit, double w, double h) {
    final dst = Rect.fromLTWH(0, 0, w, h);
    if (img == null) {
      c.drawRect(dst, Paint()..color = const Color(0x22000000));
      c.drawLine(dst.topLeft, dst.bottomRight, Paint()..color = const Color(0x55000000));
      c.drawLine(dst.topRight, dst.bottomLeft, Paint()..color = const Color(0x55000000));
      return;
    }
    final src = Rect.fromLTWH(0, 0, img.width.toDouble(), img.height.toDouble());
    final fitted = applyBoxFit(
      switch (fit) {
        ImageFit.contain => BoxFit.contain,
        ImageFit.cover => BoxFit.cover,
        ImageFit.fill => BoxFit.fill,
      },
      src.size,
      dst.size,
    );
    final s = Alignment.center.inscribe(fitted.source, src);
    final d = Alignment.center.inscribe(fitted.destination, dst);
    c.save();
    c.clipRect(dst);
    c.drawImageRect(img, s, d, Paint()..filterQuality = FilterQuality.medium);
    c.restore();
  }
}
