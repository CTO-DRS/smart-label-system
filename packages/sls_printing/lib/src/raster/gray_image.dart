import 'dart:typed_data';

import 'mono_bitmap.dart';

/// 8-bit grayscale image, 0 = black, 255 = white, row-major, no padding.
class GrayImage {
  GrayImage(this.width, this.height, [Uint8List? pixels])
    : pixels = pixels ?? (Uint8List(width * height)..fillRange(0, width * height, 255)) {
    if (width <= 0 || height <= 0) throw ArgumentError('empty image');
    if (this.pixels.length != width * height) throw ArgumentError('pixel count');
  }

  /// From RGBA8888 bytes (e.g. Flutter `ImageByteFormat.rawRgba`). Alpha is
  /// composited over white; luminance uses ITU-R BT.601 integer weights.
  factory GrayImage.fromRgba(int width, int height, Uint8List rgba) {
    if (rgba.length != width * height * 4) throw ArgumentError('rgba length');
    final g = Uint8List(width * height);
    for (var i = 0, j = 0; i < g.length; i++, j += 4) {
      final a = rgba[j + 3];
      final lum = (299 * rgba[j] + 587 * rgba[j + 1] + 114 * rgba[j + 2]) ~/ 1000;
      g[i] = (lum * a + 255 * (255 - a)) ~/ 255;
    }
    return GrayImage(width, height, g);
  }

  final int width;
  final int height;
  final Uint8List pixels;

  int at(int x, int y) => pixels[y * width + x];
}

/// Hard threshold: pixels darker than [level] become black. Used for text,
/// lines and barcodes, where sharp edges matter more than tone.
MonoBitmap threshold(GrayImage img, {int level = 128}) {
  if (level < 1 || level > 255) throw RangeError.range(level, 1, 255, 'level');
  final out = MonoBitmap(img.width, img.height);
  for (var y = 0; y < img.height; y++) {
    for (var x = 0; x < img.width; x++) {
      if (img.at(x, y) < level) out.setPixel(x, y, true);
    }
  }
  return out;
}

/// Floyd–Steinberg error diffusion (weights 7/16, 3/16, 5/16, 1/16), left to
/// right on every row. Used for photos/logos only.
MonoBitmap floydSteinberg(GrayImage img) {
  final w = img.width, h = img.height;
  final err = Int16List(w * h);
  for (var i = 0; i < err.length; i++) {
    err[i] = img.pixels[i];
  }
  final out = MonoBitmap(w, h);
  for (var y = 0; y < h; y++) {
    for (var x = 0; x < w; x++) {
      final i = y * w + x;
      final old = err[i].clamp(0, 255);
      final black = old < 128;
      if (black) out.setPixel(x, y, true);
      final e = old - (black ? 0 : 255);
      if (x + 1 < w) err[i + 1] += e * 7 ~/ 16;
      if (y + 1 < h) {
        if (x > 0) err[i + w - 1] += e * 3 ~/ 16;
        err[i + w] += e * 5 ~/ 16;
        if (x + 1 < w) err[i + w + 1] += e ~/ 16;
      }
    }
  }
  return out;
}
