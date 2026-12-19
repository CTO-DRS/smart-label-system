import 'package:flutter/material.dart';

import 'palette.dart';
import 'tokens.dart';
import 'typography.dart';

/// Material 3 light and dark themes of the design system.
abstract final class SlsTheme {
  static ThemeData light() => _build(SlsPalette.light);
  static ThemeData dark() => _build(SlsPalette.dark);

  /// High-contrast variants (accessibility setting, or the OS switch).
  static ThemeData highContrastLight() => _build(SlsPalette.highContrastLight, hc: true);
  static ThemeData highContrastDark() => _build(SlsPalette.highContrastDark, hc: true);

  static ThemeData _build(ColorScheme c, {bool hc = false}) {
    final text = SlsType.textTheme(c.onSurface, c.onSurfaceVariant);
    RoundedRectangleBorder r(double v) =>
        RoundedRectangleBorder(borderRadius: BorderRadius.circular(v));
    const minSize = Size(kMinTarget, kMinTarget);
    return ThemeData(
      useMaterial3: true,
      colorScheme: c,
      brightness: c.brightness,
      fontFamily: SlsType.family,
      textTheme: text,
      scaffoldBackgroundColor: c.surface,
      materialTapTargetSize: MaterialTapTargetSize.padded,
      splashFactory: InkSparkle.splashFactory,
      appBarTheme: AppBarTheme(
        backgroundColor: c.surface,
        foregroundColor: c.onSurface,
        elevation: 0,
        scrolledUnderElevation: 0,
        centerTitle: false,
        titleTextStyle: text.titleLarge,
      ),
      cardTheme: CardThemeData(
        elevation: 0,
        color: c.surfaceContainerLow,
        shape: hc
            ? RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(SlsRadius.lg),
                side: BorderSide(color: c.outline, width: 1.5),
              )
            : r(SlsRadius.lg),
        margin: EdgeInsets.zero,
      ),
      inputDecorationTheme: InputDecorationTheme(
        filled: true,
        fillColor: c.surfaceContainerHigh,
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(SlsRadius.md),
          borderSide: BorderSide.none,
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(SlsRadius.md),
          borderSide: BorderSide(color: c.primary, width: 1.6),
        ),
        contentPadding: const EdgeInsets.symmetric(horizontal: SlsSpace.lg, vertical: SlsSpace.md),
      ),
      filledButtonTheme: FilledButtonThemeData(
        style: FilledButton.styleFrom(
          minimumSize: minSize,
          shape: r(SlsRadius.md),
          textStyle: text.labelLarge,
        ),
      ),
      outlinedButtonTheme: OutlinedButtonThemeData(
        style: OutlinedButton.styleFrom(
          minimumSize: minSize,
          shape: r(SlsRadius.md),
          side: BorderSide(color: hc ? c.outline : c.outlineVariant, width: hc ? 1.5 : 1),
        ),
      ),
      textButtonTheme: TextButtonThemeData(
        style: TextButton.styleFrom(minimumSize: minSize, shape: r(SlsRadius.md)),
      ),
      iconButtonTheme: IconButtonThemeData(style: IconButton.styleFrom(minimumSize: minSize)),
      chipTheme: ChipThemeData(
        shape: r(SlsRadius.sm),
        side: BorderSide(color: c.outlineVariant),
        labelStyle: text.labelMedium,
      ),
      bottomSheetTheme: BottomSheetThemeData(
        backgroundColor: c.surfaceContainerLow,
        showDragHandle: true,
        shape: const RoundedRectangleBorder(
          borderRadius: BorderRadius.vertical(top: Radius.circular(SlsRadius.xl)),
        ),
      ),
      dialogTheme: DialogThemeData(backgroundColor: c.surfaceContainerLow, shape: r(SlsRadius.xl)),
      snackBarTheme: SnackBarThemeData(behavior: SnackBarBehavior.floating, shape: r(SlsRadius.md)),
      navigationRailTheme: NavigationRailThemeData(
        backgroundColor: c.surface,
        indicatorColor: c.primaryContainer,
        selectedIconTheme: IconThemeData(color: c.onPrimaryContainer),
        labelType: NavigationRailLabelType.all,
      ),
      segmentedButtonTheme: SegmentedButtonThemeData(
        style: SegmentedButton.styleFrom(minimumSize: minSize),
      ),
      tooltipTheme: const TooltipThemeData(waitDuration: Duration(milliseconds: 500)),
      dividerTheme: DividerThemeData(color: c.outlineVariant, space: 1),
      pageTransitionsTheme: const PageTransitionsTheme(
        builders: {
          TargetPlatform.android: FadeForwardsPageTransitionsBuilder(),
          TargetPlatform.windows: FadeForwardsPageTransitionsBuilder(),
          TargetPlatform.linux: FadeForwardsPageTransitionsBuilder(),
        },
      ),
    );
  }
}
