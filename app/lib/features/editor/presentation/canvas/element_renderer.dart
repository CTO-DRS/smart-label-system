import 'dart:math' as math;
import 'dart:ui' as ui;

import 'package:flutter/material.dart';
import 'package:sls_core/sls_core.dart';
import 'package:sls_printing/sls_printing.dart';

/// Draws one element in *document* space (canvas already scaled so that
/// 1 unit = 1 hmm and translated to the element's frame origin).
///
/// Bar codes and QR codes are real symbols (pure-Dart `barcode`/`qr`
/// encoders via sls_printing), so the editor preview is scannable. When
/// [hmmPerDot] is set (printing), module widths are snapped to whole printer
/// dots and drawn without anti-aliasing so every bar is an exact number of
/// dots wide.
class ElementRenderer {
  const ElementRenderer({this.images = const {}, this.hmmPerDot});
  final Map<String, ui.Image> images;
  final double? hmmPerDot;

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
          // Bundled IBM Plex Sans Arabic unless the design names a font, so
          // Arabic shapes the same on every device and in the print raster.
          fontFamily: s.fontFamily ?? 'IBMPlexSansArabic',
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

  /// Module width in hmm: whole dots when printing, else fill the frame.
  double _module(int modules, double available) {
    final d = hmmPerDot;
    if (d == null) return available / modules;
    final dots = (available / d).floor() ~/ modules;
    return (dots < 1 ? 1 : dots) * d;
  }

  void _invalid(Canvas c, double w, double h) {
    final p = Paint()
      ..color = const Color(0xFFD32F2F)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 20;
    c.drawRect(Rect.fromLTWH(0, 0, w, h), p);
    c.drawLine(Offset.zero, Offset(w, h), p);
  }

  void _barcode(Canvas c, BarcodeElement e, double w, double h) {
    final LinearSymbol sym;
    try {
      sym = encodeLinear(e.symbology, e.data);
    } on SymbolEncodingException {
      return _invalid(c, w, h);
    }
    final black = Paint()
      ..color = Color(e.style.strokeColor)
      ..isAntiAlias = hmmPerDot == null;
    final textH = e.showText ? math.min(h * 0.25, 350.0) : 0.0;
    final barsH = h - textH;
    final m = _module(sym.modules, w);
    var x = math.max(0.0, (w - m * sym.modules) / 2);
    for (var i = 0; i < sym.runs.length; i++) {
      final rw = sym.runs[i] * m;
      if (i.isEven) c.drawRect(Rect.fromLTWH(x, 0, rw, barsH), black);
      x += rw;
    }
    if (e.showText && textH > 0) {
      final tp = TextPainter(
        text: TextSpan(
          text: sym.text,
          style: TextStyle(
            color: black.color,
            fontSize: textH * 0.8,
            fontFamily: 'IBMPlexSansArabic',
          ),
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
    final MatrixSymbol sym;
    try {
      // QR or GS1 DataMatrix, the same encoder the printer path uses.
      sym = encodeMatrix(e);
    } on SymbolEncodingException {
      return _invalid(c, w, h);
    }
    final black = Paint()
      ..color = Color(e.style.strokeColor)
      ..isAntiAlias = hmmPerDot == null;
    final side = math.min(w, h);
    final m = _module(sym.size, side);
    final ox = (w - m * sym.size) / 2, oy = (h - m * sym.size) / 2;
    for (var y = 0; y < sym.size; y++) {
      for (var x = 0; x < sym.size; x++) {
        if (sym.isDark(x, y)) c.drawRect(Rect.fromLTWH(ox + x * m, oy + y * m, m, m), black);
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
