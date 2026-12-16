import 'dart:convert';
import 'dart:typed_data';

import '../raster/mono_bitmap.dart';

/// Minimal CPCL writer (Zebra mobile printers). Optional language: the label
/// goes as one EXPANDED-GRAPHICS bitmap.
///
/// Sources: CPCL Programming Language Manual, Zebra P1073699 — "Every line
/// in the command session must be terminated with both carriage-return and
/// line-feed characters"; Command Start Line `! {offset} 200 200 {height}
/// {qty}` (resolution "typically both 200"), sessions end with `PRINT`
/// (https://www.zebra.com/content/dam/support-dam/en/documentation/unrestricted/guide/software/cpcl-pm-en.pdf).
/// `EG {width bytes} {height} {x} {y} {hex data}` with "a 0 = white dot and
/// 1 = black dot", MSB = leftmost dot, then `FORM` and `PRINT` (Zebra
/// "Using the CG command to print bitmap images",
/// https://cpws.zebra.com/cpws/docs/comtec/cgcommand.pdf).
class CpclBuilder {
  final BytesBuilder _out = BytesBuilder(copy: false);

  void _line(String s) => _out.add(latin1.encode('$s\r\n'));

  /// Command Start Line. [quantity] max 1024.
  void start({required int heightDots, int quantity = 1, int offset = 0}) {
    RangeError.checkValueInInterval(heightDots, 1, 65535, 'height');
    RangeError.checkValueInInterval(quantity, 1, 1024, 'qty');
    _line('! $offset 200 200 $heightDots $quantity');
  }

  /// `EG` expanded graphics, hex, 1 = black.
  void graphic(int x, int y, MonoBitmap bmp) {
    if (x < 0 || y < 0) throw RangeError('position ($x,$y)');
    _line('EG ${bmp.bytesPerRow} ${bmp.height} $x $y ${bmp.toZplHex()}');
  }

  /// `FORM`: feed to the next top of form after printing.
  void form() => _line('FORM');

  /// `PRINT`: ends the session and prints.
  void print() => _line('PRINT');

  Uint8List takeBytes() => _out.takeBytes();
}
