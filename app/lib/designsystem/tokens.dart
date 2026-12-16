import 'package:flutter/material.dart';

/// Design tokens. Every spacing, radius and colour used by the UI comes from
/// here so the look stays consistent and themable.
abstract final class SlsSpace {
  static const double xs = 4;
  static const double sm = 8;
  static const double md = 12;
  static const double lg = 16;
  static const double xl = 24;
  static const double xxl = 32;
}

abstract final class SlsRadius {
  static const double sm = 8;
  static const double md = 14;
  static const double lg = 20;
  static const double xl = 28;
}

abstract final class SlsColors {
  /// Brand seed: deep teal (calm, readable on both themes).
  static const Color seed = Color(0xFF0F766E);
  static const Color accent = Color(0xFFF59E0B);

  static const Color canvasPaper = Color(0xFFFFFFFF);
  static const Color selection = Color(0xFF2563EB);
  static const Color guide = Color(0xFFE11D48);
  static const Color gridLight = Color(0x14000000);
  static const Color gridDark = Color(0x1FFFFFFF);
}

abstract final class SlsBreakpoints {
  /// At or above this width the editor shows side panels instead of sheets.
  static const double wide = 900;
}

abstract final class SlsDurations {
  static const Duration fast = Duration(milliseconds: 150);
  static const Duration normal = Duration(milliseconds: 250);
}
