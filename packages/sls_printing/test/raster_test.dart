import 'dart:typed_data';

import 'package:sls_printing/sls_printing.dart';
import 'package:test/test.dart';

void main() {
  test('MonoBitmap pixel ops and bounds', () {
    final b = MonoBitmap(10, 3)..fillRect(2, 1, 3, 5);
    expect(b.bytesPerRow, 2);
    expect(b.getPixel(2, 1), isTrue);
    expect(b.getPixel(5, 1), isFalse);
    expect(b.blackCount, 6);
    expect(b.blackBounds(), (2, 1, 3, 2));
    expect(MonoBitmap(4, 4).blackBounds(), isNull);
    expect(() => b.getPixel(10, 0), throwsRangeError);
  });

  test('crop aligns width to 8 dots and pads with white', () {
    final b = MonoBitmap(20, 4)..setPixel(19, 3, true);
    final c = b.crop(15, 2, 10, 3); // reaches past the right edge
    expect(c.width, 16);
    expect(c.height, 3);
    expect(c.getPixel(4, 1), isTrue);
    expect(c.blackCount, 1);
    expect(alignTo8(1), 8);
    expect(alignTo8(8), 8);
    expect(alignTo8(9), 16);
  });

  test('blitOr', () {
    final dst = MonoBitmap(8, 8)..setPixel(0, 0, true);
    dst.blitOr(MonoBitmap(2, 2)..setPixel(1, 1, true), 6, 6);
    expect(dst.getPixel(7, 7), isTrue);
    expect(dst.getPixel(0, 0), isTrue);
    expect(dst.blackCount, 2);
  });

  test('EPL2 GW polarity: black = 0, padding bits white = 1', () {
    final b = MonoBitmap(10, 1)
      ..setPixel(0, 0, true)
      ..setPixel(9, 0, true);
    // in memory: 1000 0000 | 01xx xxxx ; GW: 0111 1111 | 1011 1111
    expect(b.bits, [0x80, 0x40]);
    expect(b.toEpl2GwData(), [0x7F, 0xBF]);
    expect(b.toZplHex(), '8040');
  });

  test('threshold', () {
    final g = GrayImage(3, 1, Uint8List.fromList([0, 127, 128]));
    final m = threshold(g);
    expect([m.getPixel(0, 0), m.getPixel(1, 0), m.getPixel(2, 0)], [true, true, false]);
    expect(() => threshold(g, level: 0), throwsRangeError);
  });

  test('fromRgba composites alpha over white', () {
    final rgba = Uint8List.fromList([0, 0, 0, 255, 0, 0, 0, 0, 255, 255, 255, 255]);
    final g = GrayImage.fromRgba(3, 1, rgba);
    expect(g.pixels, [0, 255, 255]);
  });

  test('Floyd-Steinberg keeps average tone and extremes', () {
    const w = 64, h = 64;
    final flat = GrayImage(w, h, Uint8List(w * h)..fillRange(0, w * h, 128));
    final fs = floydSteinberg(flat);
    final ratio = fs.blackCount / (w * h);
    expect(ratio, closeTo(0.5, 0.03));
    expect(floydSteinberg(GrayImage(8, 8)).isBlank, isTrue);
    expect(floydSteinberg(GrayImage(8, 8, Uint8List(64))).blackCount, 64);
  });

  test('memory estimate: 104 x 279 mm @203 dpi is about 232 KB', () {
    expect(MemoryEstimate.packedBytes(832, 2232), 232128);
    expect(MemoryEstimate.packedBytes(9, 1), 2);
    expect(MemoryEstimate.tlp2844SramBytes, 262144);
  });
}
