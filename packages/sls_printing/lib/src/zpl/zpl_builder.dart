import 'dart:convert';
import 'dart:typed_data';

import '../field_sanitizer.dart';
import '../raster/mono_bitmap.dart';

/// ZPL II bar code commands used by this app (ZPL II Programming Guide
/// 45541L-004 Rev. A): `^BC` Code 128 p.47, `^B3` Code 39 p.22, `^BE`
/// EAN-13 p.63, `^B8` EAN-8 p.35, `^BU` UPC-A p.97.
enum ZplBarcode { code128, code39, ean13, ean8, upcA }

/// ZPL media tracking `^MN` (p.228): N continuous, Y web/gap, M mark.
enum ZplMedia { gap, mark, continuous }

/// Basic ZPL II writer for future ZPL printers. The TLP 2844 does NOT speak
/// ZPL (only the TLP 2844-Z does); this is not used for it.
class ZplBuilder {
  final StringBuffer _sb = StringBuffer();

  static void _pos(int x, int y) {
    if (x < 0 || y < 0 || x > 32000 || y > 32000) throw RangeError('position ($x,$y)');
  }

  /// `~SD` darkness 00–30 (p.252). Sent before `^XA`.
  void darkness(int value) {
    RangeError.checkValueInInterval(value, 0, 30, '~SD');
    _sb.write('~SD${value.toString().padLeft(2, '0')}\n');
  }

  /// `^XA` start format (p.279).
  void start() => _sb.write('^XA\n');

  /// `^PW` print width (p.249), `^LL` label length (p.218), `^LH` home (p.217).
  void labelSize(int widthDots, int lengthDots) {
    RangeError.checkValueInInterval(widthDots, 2, 32000, '^PW');
    RangeError.checkValueInInterval(lengthDots, 1, 32000, '^LL');
    _sb.write('^PW$widthDots\n^LL$lengthDots\n^LH0,0\n');
  }

  /// `^MN` media tracking (p.228).
  void media(ZplMedia m) => _sb.write(
    '^MN${switch (m) {
      ZplMedia.gap => 'Y',
      ZplMedia.mark => 'M',
      ZplMedia.continuous => 'N',
    }}\n',
  );

  /// `^PR` print speed in inches/second (p.245), accepted 1–14.
  void speed(int ips) {
    RangeError.checkValueInInterval(ips, 1, 14, '^PR');
    _sb.write('^PR$ips\n');
  }

  /// `^FO` origin + `^A0N` scalable font height/width (pp.146, 12) + field.
  void text(int x, int y, String data, {required int heightDots, int? widthDots}) {
    _pos(x, y);
    RangeError.checkValueInInterval(heightDots, 10, 32000, '^A h');
    _sb.write('^FO$x,$y^A0N,$heightDots,${widthDots ?? heightDots}${zplFieldData(data)}\n');
  }

  /// `^BY` module/ratio/height (p.103) then the bar code command.
  void barcode(
    int x,
    int y,
    ZplBarcode type,
    String data, {
    required int module,
    required int height,
    bool humanReadable = true,
  }) {
    _pos(x, y);
    RangeError.checkValueInInterval(module, 1, 10, '^BY w');
    RangeError.checkValueInInterval(height, 1, 32000, 'height');
    final hr = humanReadable ? 'Y' : 'N';
    final cmd = switch (type) {
      ZplBarcode.code128 => '^BCN,$height,$hr,N,N',
      ZplBarcode.code39 => '^B3N,N,$height,$hr,N',
      ZplBarcode.ean13 => '^BEN,$height,$hr,N',
      ZplBarcode.ean8 => '^B8N,$height,$hr,N',
      ZplBarcode.upcA => '^BUN,$height,$hr,N,Y',
    };
    _sb.write('^FO$x,$y^BY$module,2.0,$height$cmd${zplFieldData(data)}\n');
  }

  /// `^GB` graphic box width, height, thickness (p.155); thickness = min
  /// side gives a filled rectangle.
  void box(int x, int y, int w, int h, int thickness) {
    _pos(x, y);
    if (w < 1 || h < 1 || thickness < 1) throw RangeError('box size');
    _sb.write('^FO$x,$y^GB$w,$h,$thickness^FS\n');
  }

  /// `^GFA` graphic field, ASCII hex (pp.160–161): total bytes, field
  /// bytes, bytes per row, data. 1 bits print black.
  void graphic(int x, int y, MonoBitmap bitmap) {
    _pos(x, y);
    final n = bitmap.bits.length;
    _sb.write('^FO$x,$y^GFA,$n,$n,${bitmap.bytesPerRow},${bitmap.toZplHex()}^FS\n');
  }

  /// `^PQ` quantity (p.244) and `^XZ` end format (p.283).
  void end({int copies = 1}) {
    RangeError.checkValueInInterval(copies, 1, 99999999, '^PQ');
    _sb.write('^PQ$copies\n^XZ\n');
  }

  Uint8List takeBytes() {
    final bytes = ascii.encode(_sb.toString());
    _sb.clear();
    return bytes;
  }
}
