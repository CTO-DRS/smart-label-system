import 'dart:typed_data';

import '../raster/mono_bitmap.dart';

/// Writes the few ESC/POS commands a label needs, from the Epson ESC/POS
/// Command Reference for TM Printers:
/// - `ESC @` initialize printer (1B 40):
///   https://download4.epson.biz/sec_pubs/pos/reference_en/escpos/esc_atsign.html
/// - `GS v 0 m xL xH yL yH d1…dk` print raster bit image (1D 76 30): "Data
///   (d) specifies a bit printed to 1 and not printed to 0"; xL+xH×256 =
///   bytes per row, yL+yH×256 = rows:
///   https://download4.epson.biz/sec_pubs/pos/reference_en/escpos/gs_lv_0.html
/// - `GS V m n` Function B (1D 56 65|66 n): feed to the cutting position
///   plus n and cut (65 full, 66 partial):
///   https://download4.epson.biz/sec_pubs/pos/reference_en/escpos/gs_cv.html
class EscPosBuilder {
  final BytesBuilder _out = BytesBuilder(copy: false);

  /// Rows per `GS v 0` band. The row limit differs by model (1–2303 on most
  /// TM models, up to 4607 on some); 255 keeps yH = 0, accepted by all.
  static const maxBandRows = 255;

  /// `ESC @`.
  void initialize() => _out.add(const [0x1B, 0x40]);

  /// The bitmap as `GS v 0` normal-mode bands of at most [maxBandRows] rows.
  void raster(MonoBitmap bmp) {
    final bpr = bmp.bytesPerRow;
    if (bpr > 65535) throw RangeError('raster too wide');
    for (var y0 = 0; y0 < bmp.height; y0 += maxBandRows) {
      final rows = bmp.height - y0 < maxBandRows ? bmp.height - y0 : maxBandRows;
      _out
        ..add([0x1D, 0x76, 0x30, 0x00, bpr & 0xFF, bpr >> 8, rows & 0xFF, rows >> 8])
        ..add(Uint8List.sublistView(bmp.bits, y0 * bpr, (y0 + rows) * bpr));
    }
  }

  /// `LF` × [lines].
  void feedLines(int lines) {
    for (var i = 0; i < lines; i++) {
      _out.addByte(0x0A);
    }
  }

  /// `GS V 66 n`: feed n×(vertical motion unit) past the cut position and
  /// partial-cut (Function B).
  void feedAndCut({int feed = 0, bool partial = true}) {
    RangeError.checkValueInInterval(feed, 0, 255, 'n');
    _out.add([0x1D, 0x56, partial ? 66 : 65, feed]);
  }

  Uint8List takeBytes() => _out.takeBytes();
}
