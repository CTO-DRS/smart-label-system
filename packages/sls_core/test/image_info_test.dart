import 'dart:typed_data';

import 'package:sls_core/sls_core.dart';
import 'package:test/test.dart';

Uint8List png(int w, int h) {
  final b = Uint8List(33);
  b.setAll(0, [
    0x89,
    0x50,
    0x4E,
    0x47,
    0x0D,
    0x0A,
    0x1A,
    0x0A,
    0,
    0,
    0,
    13,
    0x49,
    0x48,
    0x44,
    0x52,
  ]);
  ByteData.sublistView(b)
    ..setUint32(16, w)
    ..setUint32(20, h);
  return b;
}

Uint8List jpeg(int w, int h, {int sof = 0xC0}) => Uint8List.fromList([
  0xFF, 0xD8, //
  0xFF, 0xE0, 0x00, 0x10, ...List.filled(14, 0), // APP0, 16 bytes
  0xFF, 0xDB, 0x00, 0x04, 0, 0, // DQT stub
  0xFF, sof, 0x00, 0x11, 0x08, h >> 8, h & 255, w >> 8, w & 255, 3, ...List.filled(9, 0),
  0xFF, 0xD9,
]);

void main() {
  test('PNG and JPEG headers (baseline and progressive)', () {
    final p = sniffImage(png(640, 200))!;
    expect((p.mime, p.width, p.height), ('image/png', 640, 200));
    final j = sniffImage(jpeg(300, 1200))!;
    expect((j.mime, j.width, j.height), ('image/jpeg', 300, 1200));
    expect(sniffImage(jpeg(10, 20, sof: 0xC2))!.height, 20);
  });

  test('rejects other formats and damaged headers', () {
    expect(sniffImage([0x47, 0x49, 0x46, 0x38, 0x39, 0x61]), isNull); // GIF
    expect(sniffImage(png(0, 10)), isNull);
    expect(
      sniffImage(Uint8List.fromList([0xFF, 0xD8, 0x00, 0x00, 0, 0, 0, 0, 0, 0, 0, 0])),
      isNull,
    );
    expect(sniffImage(const []), isNull);
    // DHT (C4) is not a frame header.
    expect(sniffImage(jpeg(5, 5, sof: 0xC4)), isNull);
  });

  test('image frame keeps the aspect ratio and stays centred inside the label', () {
    const canvas = LabelCanvas(width: 5000, height: 2500);
    final wide = imageFrameFor(800, 200, canvas);
    expect(wide.width, 3000);
    expect(wide.height, 750);
    expect(wide.x, 1000);
    expect(wide.y, 875);
    final tall = imageFrameFor(100, 1000, canvas);
    expect(tall.height, 1500);
    expect(tall.width, 150);
    expect(() => imageFrameFor(0, 1, canvas), throwsArgumentError);
  });
}
