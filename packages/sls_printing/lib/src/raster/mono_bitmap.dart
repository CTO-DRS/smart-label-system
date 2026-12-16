import 'dart:typed_data';

import 'package:sls_core/sls_core.dart';

/// A 1-bit-per-pixel image, rows padded to whole bytes, MSB first.
/// A set bit means *black* (dot burned).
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

  void _check(int x, int y) {
    if (x < 0 || y < 0 || x >= width || y >= height) {
      throw RangeError('pixel ($x,$y) outside ${width}x$height');
    }
  }
}

/// Renders a document to a monochrome bitmap at a given dpi. Implemented in
/// Phase 2 by the Flutter app (Flutter shapes Arabic text correctly); kept as
/// an interface so the printing engine stays pure Dart and testable.
abstract interface class LabelRasterizer {
  Future<MonoBitmap> rasterize(LabelDocument document, {required int dpi});
}
