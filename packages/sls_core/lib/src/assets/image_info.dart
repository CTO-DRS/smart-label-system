import 'dart:typed_data';

import 'package:meta/meta.dart';

import '../document/frame.dart';
import '../document/label_document.dart';

/// Format and pixel size of an image file, read from its header only.
@immutable
class ImageHeader {
  const ImageHeader(this.mime, this.width, this.height);
  final String mime;
  final int width;
  final int height;
}

/// Reads PNG (IHDR) and JPEG (SOFn) headers. Returns `null` for anything
/// else or a damaged header. Insertion accepts PNG and JPEG only.
ImageHeader? sniffImage(List<int> bytes) {
  final b = bytes is Uint8List ? bytes : Uint8List.fromList(bytes);
  if (b.length >= 24 &&
      b[0] == 0x89 &&
      b[1] == 0x50 &&
      b[2] == 0x4E &&
      b[3] == 0x47 && // \x89PNG
      b[12] == 0x49 &&
      b[13] == 0x48 &&
      b[14] == 0x44 &&
      b[15] == 0x52) {
    // IHDR
    final d = ByteData.sublistView(b);
    final w = d.getUint32(16), h = d.getUint32(20);
    return w > 0 && h > 0 && w <= 30000 && h <= 30000 ? ImageHeader('image/png', w, h) : null;
  }
  if (b.length >= 4 && b[0] == 0xFF && b[1] == 0xD8) {
    var i = 2;
    while (i + 9 < b.length) {
      if (b[i] != 0xFF) return null;
      final marker = b[i + 1];
      if (marker == 0xFF) {
        i++;
        continue;
      }
      if (marker == 0xD8 || marker == 0x01 || (marker >= 0xD0 && marker <= 0xD7)) {
        i += 2;
        continue;
      }
      final len = (b[i + 2] << 8) | b[i + 3];
      if (len < 2) return null;
      final isSof =
          marker >= 0xC0 && marker <= 0xCF && marker != 0xC4 && marker != 0xC8 && marker != 0xCC;
      if (isSof) {
        final h = (b[i + 5] << 8) | b[i + 6];
        final w = (b[i + 7] << 8) | b[i + 8];
        return w > 0 && h > 0 ? ImageHeader('image/jpeg', w, h) : null;
      }
      i += 2 + len;
    }
  }
  return null;
}

/// A frame for an image of [pxWidth]×[pxHeight] pixels: aspect ratio kept,
/// at most [fraction] of the label in each direction, centred.
Frame imageFrameFor(int pxWidth, int pxHeight, LabelCanvas canvas, {double fraction = 0.6}) {
  if (pxWidth <= 0 || pxHeight <= 0) throw ArgumentError('empty image');
  final maxW = canvas.width * fraction, maxH = canvas.height * fraction;
  final k = (maxW / pxWidth) < (maxH / pxHeight) ? maxW / pxWidth : maxH / pxHeight;
  final w = (pxWidth * k).round().clamp(100, canvas.width);
  final h = (pxHeight * k).round().clamp(100, canvas.height);
  return Frame(x: (canvas.width - w) ~/ 2, y: (canvas.height - h) ~/ 2, width: w, height: h);
}
