import 'package:flutter/material.dart';

import 'tokens.dart';

/// Hand-tuned colour schemes (not seed-generated) so the ink base and the
/// accent stay exactly on brand. Text/background pairs meet WCAG AA
/// (≥ 4.5:1 for body text); checked in test/theme/contrast_test.dart.
abstract final class SlsPalette {
  static const ColorScheme dark = ColorScheme(
    brightness: Brightness.dark,
    primary: SlsColors.teal,
    onPrimary: Color(0xFF00201C),
    primaryContainer: Color(0xFF0E3B36),
    onPrimaryContainer: Color(0xFFB9FFF4),
    secondary: SlsColors.lime,
    onSecondary: Color(0xFF1A2600),
    secondaryContainer: Color(0xFF2C3A0C),
    onSecondaryContainer: Color(0xFFE2FFB0),
    tertiary: SlsColors.amber,
    onTertiary: Color(0xFF2E1A00),
    error: Color(0xFFFF7A7A),
    onError: Color(0xFF3B0000),
    errorContainer: Color(0xFF5C1A1A),
    onErrorContainer: Color(0xFFFFDAD6),
    surface: Color(0xFF0E1218),
    onSurface: Color(0xFFE8ECF1),
    onSurfaceVariant: Color(0xFFA3ADBA),
    surfaceContainerLowest: Color(0xFF080A0E),
    surfaceContainerLow: Color(0xFF131820),
    surfaceContainer: Color(0xFF181E27),
    surfaceContainerHigh: Color(0xFF1F2630),
    surfaceContainerHighest: Color(0xFF28303C),
    outline: Color(0xFF5A6575),
    outlineVariant: Color(0xFF2A323E),
    inverseSurface: Color(0xFFE8ECF1),
    onInverseSurface: Color(0xFF11151C),
    inversePrimary: SlsColors.tealDeep,
    shadow: Colors.black,
    scrim: Colors.black,
  );

  static const ColorScheme light = ColorScheme(
    brightness: Brightness.light,
    primary: SlsColors.tealDeep,
    onPrimary: Colors.white,
    primaryContainer: Color(0xFFC9F7EF),
    onPrimaryContainer: Color(0xFF00201C),
    secondary: Color(0xFF4A6B00),
    onSecondary: Colors.white,
    secondaryContainer: Color(0xFFDDF7A6),
    onSecondaryContainer: Color(0xFF141F00),
    tertiary: Color(0xFF8A5300),
    onTertiary: Colors.white,
    error: Color(0xFFB3261E),
    onError: Colors.white,
    errorContainer: Color(0xFFF9DEDC),
    onErrorContainer: Color(0xFF410E0B),
    surface: Color(0xFFF6F4EF),
    onSurface: Color(0xFF11151C),
    onSurfaceVariant: Color(0xFF4A5462),
    surfaceContainerLowest: Color(0xFFFFFFFF),
    surfaceContainerLow: Color(0xFFF0EEE8),
    surfaceContainer: Color(0xFFEAE7E0),
    surfaceContainerHigh: Color(0xFFE3E0D8),
    surfaceContainerHighest: Color(0xFFDBD7CE),
    outline: Color(0xFF7D8694),
    outlineVariant: Color(0xFFD2CEC4),
    inverseSurface: SlsColors.ink2,
    onInverseSurface: Color(0xFFE8ECF1),
    inversePrimary: SlsColors.teal,
    shadow: Colors.black,
    scrim: Colors.black,
  );
}
