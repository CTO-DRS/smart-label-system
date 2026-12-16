import 'dart:typed_data';

import 'package:sls_core/sls_core.dart';

/// A 1-bit-per-pixel image, rows padded to whole bytes, MSB = leftmost dot.
/// In memory a set bit means *black* (dot burned). Printer languages that use
/// the opposite polarity (EPL2 `GW`) convert on output, see [toEpl2GwData].
class MonoBitmap {
  MonoBitmap(this.width, this.height, [Uint8List? bits])
    : bits = bits ?? Uint8List(((width + 7) >> 3) * height) {
    if (width <= 0 || height <= 0) throw ArgumentError('empty bitmap');
    if (this.bits.length != bytesPerRow * height) {
      throw ArgumentError('bits length ${this.bits.length} != ${bytesPerRow * height}');
    }
  }

  final int width;
  final int height;
  final Uint8List bits;

  int get bytesPerRow => (width + 7) >> 3;

  bool getPixel(int x, int y) {
    _check(x, y);
    return bits[y * bytesPerRow + (x >> 3)] & (0x80 >> (x & 7)) != 0;
  }

  void setPixel(int x, int y, bool black) {
    _check(x, y);
    final i = y * bytesPerRow + (x >> 3);
    final m = 0x80 >> (x & 7);
    bits[i] = black ? bits[i] | m : bits[i] & ~m;
  }

  /// Fills an axis-aligned rectangle (clipped to the bitmap) with black.
  void fillRect(int x, int y, int w, int h) {
    final x0 = x < 0 ? 0 : x, y0 = y < 0 ? 0 : y;
    final x1 = x + w > width ? width : x + w, y1 = y + h > height ? height : y + h;
    for (var yy = y0; yy < y1; yy++) {
      for (var xx = x0; xx < x1; xx++) {
        setPixel(xx, yy, true);
      }
    }
  }

  /// True when no dot is black.
  bool get isBlank => !bits.any((b) => b != 0);

  int get blackCount {
    var n = 0;
    for (var y = 0; y < height; y++) {
      for (var x = 0; x < width; x++) {
        if (getPixel(x, y)) n++;
      }
    }
    return n;
  }

  /// Copies a region. Parts outside this bitmap are white. The result width
  /// is rounded up to a multiple of 8 dots so it maps 1:1 onto whole bytes
  /// (EPL2 `GW` p3 and ZPL `^GF` d are given in bytes).
  MonoBitmap crop(int x, int y, int w, int h) {
    final out = MonoBitmap(alignTo8(w), h);
    for (var yy = 0; yy < h; yy++) {
      final sy = y + yy;
      if (sy < 0 || sy >= height) continue;
      for (var xx = 0; xx < w; xx++) {
        final sx = x + xx;
        if (sx >= 0 && sx < width && getPixel(sx, sy)) out.setPixel(xx, yy, true);
      }
    }
    return out;
  }

  /// Draws [src] on top of this bitmap at ([x], [y]) with OR semantics.
  void blitOr(MonoBitmap src, int x, int y) {
    for (var yy = 0; yy < src.height; yy++) {
      final ty = y + yy;
      if (ty < 0 || ty >= height) continue;
      for (var xx = 0; xx < src.width; xx++) {
        final tx = x + xx;
        if (tx >= 0 && tx < width && src.getPixel(xx, yy)) setPixel(tx, ty, true);
      }
    }
  }

  /// Bounding box of the black dots as (x, y, w, h), or null when blank.
  (int, int, int, int)? blackBounds() {
    var minX = width, minY = height, maxX = -1, maxY = -1;
    for (var y = 0; y < height; y++) {
      for (var x = 0; x < width; x++) {
        if (!getPixel(x, y)) continue;
        if (x < minX) minX = x;
        if (x > maxX) maxX = x;
        if (y < minY) minY = y;
        if (y > maxY) maxY = y;
      }
    }
    return maxX < 0 ? null : (minX, minY, maxX - minX + 1, maxY - minY + 1);
  }

  /// EPL2 `GW` payload: same bytes with every bit inverted, because in EPL2
  /// graphic data "a 1 = white dot and 0 = black dot", MSB = leftmost dot
  /// (Zebra KB "Details related to the GW EPL Command",
  /// https://cpws.zebra.com/cpws/docs/eltron/gw_command.htm). Padding bits
  /// beyond [width] are white (1).
  Uint8List toEpl2GwData() {
    final out = Uint8List(bits.length);
    final padBits = bytesPerRow * 8 - width;
    final padMask = padBits == 0 ? 0 : (1 << padBits) - 1;
    for (var y = 0; y < height; y++) {
      for (var i = 0; i < bytesPerRow; i++) {
        final k = y * bytesPerRow + i;
        var v = ~bits[k] & 0xFF;
        if (i == bytesPerRow - 1) v |= padMask;
        out[k] = v;
      }
    }
    return out;
  }

  /// TSPL `BITMAP` payload: the same inverted polarity as EPL2 — in the TSC
  /// manual's BITMAP example (TSPL/TSPL2 Programming Manual pp.67–69) the
  /// drawn shape is the 0 bits and the background is FF. So bit 0 = printed
  /// dot; padding bits are white (1).
  Uint8List toTsplBitmapData() => toEpl2GwData();

  /// ZPL `^GFA` payload: uppercase hex, 1 = black (a comma "pads the current
  /// line with 00 (white space)", ZPL II Programming Guide 45541L-004 p.161).
  String toZplHex() {
    const hex = '0123456789ABCDEF';
    final sb = StringBuffer();
    for (final b in bits) {
      sb
        ..write(hex[b >> 4])
        ..write(hex[b & 15]);
    }
    return sb.toString();
  }

  void _check(int x, int y) {
    if (x < 0 || y < 0 || x >= width || y >= height) {
      throw RangeError('pixel ($x,$y) outside ${width}x$height');
    }
  }
}

/// Rounds [dots] up to a multiple of 8.
int alignTo8(int dots) => (dots + 7) & ~7;

/// Renders a document to a monochrome bitmap of the whole label at [dpi].
/// Implemented by the Flutter app (Flutter shapes Arabic text correctly);
/// kept as an interface so the printing engine stays pure Dart.
///
/// When [only] is given, only those element ids are drawn (the rest of the
/// label stays white). The bitmap size must be the canvas size in dots.
abstract interface class LabelRasterizer {
  Future<MonoBitmap> rasterize(LabelDocument document, {required int dpi, Set<String>? only});
}
