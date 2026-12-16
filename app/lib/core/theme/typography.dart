import 'package:flutter/material.dart';

/// Arabic-first type scale on the bundled IBM Plex Sans Arabic (OFL), which
/// also covers Latin, so both scripts share one rhythm. No letter spacing:
/// tracking breaks Arabic joining.
abstract final class SlsType {
  static const family = 'IBMPlexSansArabic';

  static TextTheme textTheme(Color on, Color muted) {
    TextStyle s(double size, FontWeight w, {double h = 1.35, Color? c}) => TextStyle(
      fontFamily: family,
      fontSize: size,
      fontWeight: w,
      height: h,
      letterSpacing: 0,
      color: c ?? on,
    );
    return TextTheme(
      displayLarge: s(52, FontWeight.w700, h: 1.15),
      displayMedium: s(42, FontWeight.w700, h: 1.15),
      displaySmall: s(34, FontWeight.w700, h: 1.2),
      headlineLarge: s(30, FontWeight.w700, h: 1.25),
      headlineMedium: s(26, FontWeight.w700, h: 1.25),
      headlineSmall: s(22, FontWeight.w600, h: 1.3),
      titleLarge: s(20, FontWeight.w600),
      titleMedium: s(16, FontWeight.w600),
      titleSmall: s(14, FontWeight.w600),
      bodyLarge: s(16, FontWeight.w400, h: 1.5),
      bodyMedium: s(14, FontWeight.w400, h: 1.5),
      bodySmall: s(12, FontWeight.w400, h: 1.45, c: muted),
      labelLarge: s(14, FontWeight.w600),
      labelMedium: s(12, FontWeight.w500),
      labelSmall: s(11, FontWeight.w500, c: muted),
    );
  }
}
