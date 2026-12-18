import 'dart:convert';
import 'dart:typed_data';

import 'package:sls_core/sls_core.dart';

import '../field_sanitizer.dart';
import '../raster/mono_bitmap.dart';

/// TSPL bar code types used by this app (TSPL/TSPL2 Programming Manual,
/// TSC 31-0000001-00 rev 3.0, BARCODE pp.56–58): `128` auto subset, `39`
/// (standard on TSPL, full ASCII on TSPL2 — identical for the standard
/// character set the editor accepts), `EAN13`, `EAN8`, `UPCA`.
enum TsplBarcode {
  code128('128'),
  code39('39'),
  ean13('EAN13'),
  ean8('EAN8'),
  upcA('UPCA'),

  /// `128M`: Code 128 with manual subsets, `!NNN` control codes (p.62);
  /// used for GS1-128 (`!105!102…`, pp.63–64).
  code128Manual('128M');

  const TsplBarcode(this.code);
  final String code;
}

/// QR error correction levels (QRCODE p.96).
enum TsplQrEcc { l, m, q, h }

/// Writes TSPL/TSPL2 commands. Every command line ends with CR LF, as in the
/// manual's hexadecimal samples (`… 0D 0A`, BITMAP p.69). Page numbers below
/// are the manual's printed page numbers:
/// https://fs.tscprinters.com/system/files/31-0000001-00_tspl_tspl2_programming_3_0.pdf
class TsplBuilder {
  final BytesBuilder _out = BytesBuilder(copy: false);

  void _line(String s) => _out.add(latin1.encode('$s\r\n'));

  static String _mm(int hmm) {
    final whole = hmm ~/ 100, frac = hmm % 100;
    if (frac == 0) return '$whole';
    return '$whole.${frac.toString().padLeft(2, '0')}'.replaceFirst(RegExp(r'0$'), '');
  }

  static void _pos(int x, int y) {
    if (x < 0 || y < 0 || x > 32000 || y > 32000) throw RangeError('position ($x,$y)');
  }

  /// `SIZE m mm,n mm` label width and length (p.1). Metric needs a space
  /// before "mm".
  void size(int widthHmm, int heightHmm) {
    if (widthHmm <= 0 || heightHmm <= 0) throw RangeError('SIZE');
    _line('SIZE ${_mm(widthHmm)} mm,${_mm(heightHmm)} mm');
  }

  /// `GAP m mm,n mm` gap and gap offset (p.3); `GAP 0,0` = continuous.
  void gap(int gapHmm, {int offsetHmm = 0}) {
    RangeError.checkValueInInterval(gapHmm, 0, 12700, 'GAP');
    _line(gapHmm == 0 ? 'GAP 0,0' : 'GAP ${_mm(gapHmm)} mm,${_mm(offsetHmm)} mm');
  }

  /// `BLINE m mm,n mm` black mark height and extra feed (p.9).
  void blackLine(int heightHmm, {int extraHmm = 0}) {
    RangeError.checkValueInInterval(heightHmm, 0, 12700, 'BLINE');
    _line('BLINE ${_mm(heightHmm)} mm,${_mm(extraHmm)} mm');
  }

  /// `SPEED n` inches per second (p.13); valid values depend on the model.
  void speed(int ips) {
    RangeError.checkValueInInterval(ips, 1, 18, 'SPEED');
    _line('SPEED $ips');
  }

  /// `DENSITY n` darkness 0–15 (p.16).
  void density(int n) {
    RangeError.checkValueInInterval(n, 0, 15, 'DENSITY');
    _line('DENSITY $n');
  }

  /// `DIRECTION n` 0 or 1 (p.17).
  void direction(int n) {
    RangeError.checkValueInInterval(n, 0, 1, 'DIRECTION');
    _line('DIRECTION $n');
  }

  /// `CLS` clears the image buffer; must come after SIZE (p.26).
  void clear() => _line('CLS');

  /// `TEXT x,y,"font",rotation,x-mul,y-mul,"content"` (pp.114–115). A double
  /// quote inside the text is written as `\["]`.
  void text(int x, int y, String content, {String font = '3', int xMul = 1, int yMul = 1}) {
    _pos(x, y);
    RangeError.checkValueInInterval(xMul, 1, 10, 'x-multiplication');
    RangeError.checkValueInInterval(yMul, 1, 10, 'y-multiplication');
    if (!isPrintableAscii(content)) throw ArgumentError('TEXT: printable ASCII only');
    _line('TEXT $x,$y,"$font",0,$xMul,$yMul,"${content.replaceAll('"', r'\["]')}"');
  }

  /// `BARCODE X,Y,"type",height,human readable,rotation,narrow,wide,"content"`
  /// (pp.56–58). Human readable 1 = below the bars, left aligned.
  void barcode(
    int x,
    int y,
    TsplBarcode type,
    String content, {
    required int height,
    required int narrow,
    required int wide,
    bool humanReadable = true,
  }) {
    _pos(x, y);
    RangeError.checkValueInInterval(height, 1, 32000, 'height');
    RangeError.checkValueInInterval(narrow, 1, 10, 'narrow');
    RangeError.checkValueInInterval(wide, 1, 30, 'wide');
    if (content.isEmpty || !isPrintableAscii(content) || content.contains('"')) {
      throw ArgumentError('BARCODE content');
    }
    _line(
      'BARCODE $x,$y,"${type.code}",$height,${humanReadable ? 1 : 0},0,$narrow,$wide,"$content"',
    );
  }

  /// `DMATRIX x,y,width,height,c126,x#,row,col,"content"` (pp.76–79): ECC
  /// 200, escape `~` (c126), `~1` = FNC1, `~~` = `~`; one FNC1 before
  /// each segment of a GS1 element string (example p.79
  /// `"~101123456789012312112345~110ABCD1234"`).
  void dmatrixGs1(int x, int y, String bracketed, {required int module, required int size}) {
    _pos(x, y);
    RangeError.checkValueInInterval(module, 1, 40, 'x#');
    final segs = Gs1Message.parseBracketed(bracketed).segments;
    final content = segs.map((s) => '~1${s.replaceAll('~', '~~')}').join();
    if (content.contains('"')) throw ArgumentError('DMATRIX content');
    final side = module * size;
    _line('DMATRIX $x,$y,$side,$side,c126,x$module,$size,$size,"$content"');
  }

  /// `QRCODE x,y,ECC,cell width,A,rotation,"content"` with automatic encoding
  /// (p.96).
  void qrcode(int x, int y, String content, {TsplQrEcc ecc = TsplQrEcc.m, int cellWidth = 4}) {
    _pos(x, y);
    RangeError.checkValueInInterval(cellWidth, 1, 10, 'cell width');
    if (content.isEmpty || !isPrintableAscii(content) || content.contains('"')) {
      throw ArgumentError('QRCODE content');
    }
    _line('QRCODE $x,$y,${ecc.name.toUpperCase()},$cellWidth,A,0,"$content"');
  }

  /// `BAR x,y,width,height` filled bar (p.52).
  void bar(int x, int y, int width, int height) {
    _pos(x, y);
    if (width < 1 || height < 1) throw RangeError('BAR size');
    _line('BAR $x,$y,$width,$height');
  }

  /// `BOX x,y,x_end,y_end,line thickness` rectangle outline (p.70).
  void box(int x, int y, int xEnd, int yEnd, int thickness) {
    _pos(x, y);
    _pos(xEnd, yEnd);
    if (xEnd <= x || yEnd <= y || thickness < 1) throw RangeError('BOX');
    _line('BOX $x,$y,$xEnd,$yEnd,$thickness');
  }

  /// `BITMAP X,Y,width,height,mode,data` (pp.67–69): width in bytes, mode 0
  /// OVERWRITE, binary data with bit 0 = printed dot
  /// ([MonoBitmap.toTsplBitmapData]).
  void bitmap(int x, int y, MonoBitmap bmp) {
    _pos(x, y);
    _out
      ..add(latin1.encode('BITMAP $x,$y,${bmp.bytesPerRow},${bmp.height},0,'))
      ..add(bmp.toTsplBitmapData())
      ..add(const [0x0D, 0x0A]);
  }

  /// `PRINT m,n` (p.31): m label sets, n copies of each.
  void print({int sets = 1, int copies = 1}) {
    RangeError.checkValueInInterval(sets, 1, 999999999, 'sets');
    RangeError.checkValueInInterval(copies, 1, 999999999, 'copies');
    _line('PRINT $sets,$copies');
  }

  Uint8List takeBytes() => _out.takeBytes();
}
