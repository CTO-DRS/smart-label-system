/// EPL2 parameter values. Every value is from the EPL Programming Guide
/// 14245L-003 Rev. A; the page is given on each type.
library;

/// `A` p3 / `B` p3 rotation (pp.43, 52).
enum Epl2Rotation {
  r0('0'),
  r90('1'),
  r180('2'),
  r270('3');

  const Epl2Rotation(this.code);
  final String code;
}

/// Resident fonts 1–5 with their cell size in dots (p.44). Cell sizes include
/// the one-dot inter-character border of Latin fonts (p.29).
enum Epl2Font {
  f1('1', 8, 12, 12, 20),
  f2('2', 10, 16, 16, 28),
  f3('3', 12, 20, 20, 36),
  f4('4', 14, 24, 24, 44),

  /// Font 5 "only supports upper case characters" (p.45).
  f5('5', 32, 48, 48, 80);

  const Epl2Font(this.code, this.w203, this.h203, this.w300, this.h300);
  final String code;
  final int w203, h203, w300, h300;

  int cellWidth(int dpi) => dpi >= 300 ? w300 : w203;
  int cellHeight(int dpi) => dpi >= 300 ? h300 : h203;
}

/// Accepted `A` multipliers: horizontal 1–6, 8; vertical 1–9 (p.44).
const epl2HorizontalMultipliers = [1, 2, 3, 4, 5, 6, 8];

/// `B` p4 bar code selection with the accepted narrow-bar (p5) range, from
/// "Table 1 • Bar Codes" (p.53). Only the types this app emits are listed.
enum Epl2Barcode {
  code39('3', 1, 10, usesWide: true),
  code39Check('3C', 1, 10, usesWide: true),
  code93('9', 1, 10),
  code128Auto('1', 1, 10),
  code128A('1A', 1, 10),
  code128B('1B', 1, 10),
  code128C('1C', 1, 10),
  ucc128('1E', 1, 10),
  codabar('K', 1, 10, usesWide: true),
  ean8('E80', 2, 4),
  ean13('E30', 2, 4),
  upcA('UA0', 2, 4),
  upcE('UE0', 2, 4),
  interleaved2of5('2', 1, 10, usesWide: true);

  const Epl2Barcode(this.code, this.minNarrow, this.maxNarrow, {this.usesWide = false});
  final String code;
  final int minNarrow, maxNarrow;

  /// Table 1 column p6 = "Y": the wide-bar width is meaningful.
  final bool usesWide;
}

/// Media sensing for `Q` (p.139).
sealed class Epl2Media {
  const Epl2Media();
}

/// Gap / notch media, `Qp1,p2` with p2 = gap in dots.
class Epl2Gap extends Epl2Media {
  const Epl2Gap(this.gapDots);
  final int gapDots;
}

/// Black line media, `Qp1,Bp2+p3`: p3 offset is required in this mode.
class Epl2BlackMark extends Epl2Media {
  const Epl2BlackMark(this.thicknessDots, this.offsetDots);
  final int thicknessDots, offsetDots;
}

/// Continuous media, `Qp1,0`.
class Epl2Continuous extends Epl2Media {
  const Epl2Continuous();
}
