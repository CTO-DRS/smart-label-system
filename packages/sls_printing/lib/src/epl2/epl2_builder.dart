import 'dart:convert';
import 'dart:typed_data';

import '../raster/mono_bitmap.dart';
import '../field_sanitizer.dart';
import 'epl2_types.dart';

/// Writes EPL2 page-mode commands. Each method validates its parameters
/// against the ranges in the EPL Programming Guide 14245L-003 Rev. A (page
/// numbers on each method) and throws [RangeError]/[ArgumentError] instead of
/// emitting a command the printer would reject or misread.
///
/// Every command line ends with LF only; "the Carriage Return (CR) character
/// is ignored by the printer" (p.23).
class Epl2Builder {
  Epl2Builder({this.dpi = 203}) {
    if (dpi != 203 && dpi != 300) throw ArgumentError.value(dpi, 'dpi', 'EPL2 is 203 or 300');
  }

  final int dpi;
  final BytesBuilder _out = BytesBuilder(copy: false);

  void _line(String cmd) {
    _out.add(ascii.encode(cmd));
    _out.addByte(0x0A);
  }

  static void _pos(int x, int y) {
    if (x < 0 || y < 0 || x > 9999 || y > 9999) {
      throw RangeError('position ($x,$y) outside 0..9999');
    }
  }

  /// A bare LF; "always send a Line Feed (LF) prior to the N command" (p.122).
  void lineFeed() => _out.addByte(0x0A);

  /// `N` clear image buffer (p.122).
  void clearImageBuffer() => _line('N');

  /// `q` label width in dots (p.137).
  void labelWidth(int dots) {
    RangeError.checkValueInInterval(dots, 8, 9999, 'q');
    _line('q$dots');
  }

  /// `Q` form length (p.139). Gap/black-line thickness is 16–240 dots at
  /// 203 dpi and 18–240 dots at 300 dpi.
  void formLength(int lengthDots, Epl2Media media) {
    RangeError.checkValueInInterval(lengthDots, 0, 65535, 'Q p1');
    final minGap = dpi >= 300 ? 18 : 16;
    switch (media) {
      case Epl2Gap(:final gapDots):
        RangeError.checkValueInInterval(gapDots, minGap, 240, 'Q p2');
        _line('Q$lengthDots,$gapDots');
      case Epl2BlackMark(:final thicknessDots, :final offsetDots):
        RangeError.checkValueInInterval(thicknessDots, minGap, 240, 'Q p2');
        RangeError.checkValueInInterval(offsetDots, 0, 65535, 'Q p3');
        _line('Q$lengthDots,B$thicknessDots+$offsetDots');
      case Epl2Continuous():
        _line('Q$lengthDots,0');
    }
  }

  /// `S` speed select (p.144). The value is model specific (TLP/LP 2844:
  /// 2, 3, 4); this method only checks the overall 0–6 span of the table.
  void speed(int value) {
    RangeError.checkValueInInterval(value, 0, 6, 'S');
    _line('S$value');
  }

  /// `D` density 0–15 (p.88).
  void density(int value) {
    RangeError.checkValueInInterval(value, 0, 15, 'D');
    _line('D$value');
  }

  /// `ZT` / `ZB` print direction (p.170).
  void printDirection({required bool fromTop}) => _line(fromTop ? 'ZT' : 'ZB');

  /// `R` reference point (p.143). Note: overrides `q` (p.138).
  void referencePoint(int x, int y) {
    _pos(x, y);
    _line('R$x,$y');
  }

  /// `A` ASCII text (p.43).
  void text(
    int x,
    int y,
    String data, {
    Epl2Rotation rotation = Epl2Rotation.r0,
    Epl2Font font = Epl2Font.f3,
    int hMul = 1,
    int vMul = 1,
    bool reverse = false,
  }) {
    _pos(x, y);
    if (!epl2HorizontalMultipliers.contains(hMul)) {
      throw RangeError.value(hMul, 'A p5', 'accepted 1–6, 8');
    }
    RangeError.checkValueInInterval(vMul, 1, 9, 'A p6');
    _line(
      'A$x,$y,${rotation.code},${font.code},$hMul,$vMul,${reverse ? 'R' : 'N'},${epl2Quoted(data)}',
    );
  }

  /// `B` bar code (p.52). [narrow] must be in the type's range (p.53);
  /// [wide] 2–30.
  void barcode(
    int x,
    int y,
    Epl2Barcode type,
    String data, {
    required int narrow,
    required int wide,
    required int height,
    bool humanReadable = true,
    Epl2Rotation rotation = Epl2Rotation.r0,
  }) {
    _pos(x, y);
    RangeError.checkValueInInterval(narrow, type.minNarrow, type.maxNarrow, 'B p5');
    RangeError.checkValueInInterval(wide, 2, 30, 'B p6');
    RangeError.checkValueInInterval(height, 1, 9999, 'B p7');
    _line(
      'B$x,$y,${rotation.code},${type.code},$narrow,$wide,$height,'
      '${humanReadable ? 'B' : 'N'},${epl2Quoted(data)}',
    );
  }

  /// `LO` black line / filled rectangle (p.118).
  void lineBlack(int x, int y, int w, int h) => _lineCmd('LO', x, y, w, h);

  /// `LE` exclusive-OR line (p.117).
  void lineXor(int x, int y, int w, int h) => _lineCmd('LE', x, y, w, h);

  void _lineCmd(String c, int x, int y, int w, int h) {
    _pos(x, y);
    if (w < 1 || h < 1) throw RangeError('line length must be >= 1 dot');
    _line('$c$x,$y,$w,$h');
  }

  /// `X` box: start, line thickness, end (p.168).
  void box(int x, int y, int thickness, int x2, int y2) {
    _pos(x, y);
    _pos(x2, y2);
    if (thickness < 1) throw RangeError.value(thickness, 'X p3');
    _line('X$x,$y,$thickness,$x2,$y2');
  }

  /// `GW` direct graphic write (p.110): `GWp1,p2,p3,p4,DATA` with p3 =
  /// width in bytes, p4 = rows, then p3 × p4 raw bytes (1 = white,
  /// see [MonoBitmap.toEpl2GwData]). A LF after DATA "doesn't hurt" (Zebra
  /// KB gw_command.htm) and keeps the next command on its own line.
  void graphic(int x, int y, MonoBitmap bitmap) {
    _pos(x, y);
    _out.add(ascii.encode('GW$x,$y,${bitmap.bytesPerRow},${bitmap.height},'));
    _out.add(bitmap.toEpl2GwData());
    _out.addByte(0x0A);
  }

  /// `P` print: label sets 1–65535 and optional copies 1–65535 (p.135).
  void print(int sets, [int? copies]) {
    RangeError.checkValueInInterval(sets, 1, 65535, 'P p1');
    if (copies != null) RangeError.checkValueInInterval(copies, 1, 65535, 'P p2');
    _line(copies == null ? 'P$sets' : 'P$sets,$copies');
  }

  /// `xa` AutoSense label and gap length (p.167).
  void autoSense() => _line('xa');

  /// `U` print configuration label (p.148).
  void printConfiguration() => _line('U');

  /// `UQ` send configuration to the host over RS-232 (p.158).
  void configurationInquiry() => _line('UQ');

  Uint8List takeBytes() => _out.takeBytes();
}
