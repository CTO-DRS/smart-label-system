import 'package:flutter/material.dart';

/// Design tokens of the "Ink & Thermal" design system (ADR 0009,
/// docs/design/DESIGN_SYSTEM.md). Every spacing, radius, elevation, motion
/// value and brand colour used by the UI comes from here.
abstract final class SlsSpace {
  static const double xxs = 2;
  static const double xs = 4;
  static const double sm = 8;
  static const double md = 12;
  static const double lg = 16;
  static const double xl = 24;
  static const double xxl = 32;
  static const double xxxl = 48;
}

abstract final class SlsRadius {
  static const double sm = 10;
  static const double md = 16;
  static const double lg = 22;
  static const double xl = 28;
  static const double pill = 999;
}

/// Shadow depths for surfaces that float (bars, sheets, the hero label).
abstract final class SlsElevation {
  static List<BoxShadow> low(Color ink) => [
    BoxShadow(color: ink.withValues(alpha: 0.10), blurRadius: 10, offset: const Offset(0, 3)),
  ];
  static List<BoxShadow> high(Color ink) => [
    BoxShadow(color: ink.withValues(alpha: 0.22), blurRadius: 30, offset: const Offset(0, 14)),
    BoxShadow(color: ink.withValues(alpha: 0.08), blurRadius: 6, offset: const Offset(0, 2)),
  ];
}

/// Brand colours. The palette is "deep ink + one electric accent + thermal
/// paper": ink surfaces, a teal→lime gradient used sparingly for the one
/// thing that matters on a screen, and a warm off-white for labels.
abstract final class SlsColors {
  static const Color ink = Color(0xFF0B0E13);
  static const Color ink2 = Color(0xFF151A22);
  static const Color graphite = Color(0xFF29313D);
  static const Color teal = Color(0xFF12D6C4);
  static const Color lime = Color(0xFFB6F23C);
  static const Color tealDeep = Color(0xFF00695F);
  static const Color amber = Color(0xFFFFB547);

  /// Direct-thermal paper: the surface every label preview sits on.
  static const Color paper = Color(0xFFFBF8F0);
  static const Color paperEdge = Color(0xFFE9E3D3);

  // Kept for the editor/painter (Phase 1 names).
  static const Color seed = teal;
  static const Color accent = lime;
  static const Color canvasPaper = paper;
  static const Color selection = Color(0xFF2F80FF);
  static const Color guide = Color(0xFFFF3D7F);
  static const Color gridLight = Color(0x14000000);
  static const Color gridDark = Color(0x1FFFFFFF);
}

abstract final class SlsGradients {
  static const LinearGradient accent = LinearGradient(
    begin: AlignmentDirectional.bottomStart,
    end: AlignmentDirectional.topEnd,
    colors: [SlsColors.teal, SlsColors.lime],
  );

  static const LinearGradient inkGlow = LinearGradient(
    begin: Alignment.topCenter,
    end: Alignment.bottomCenter,
    colors: [Color(0xFF1C2430), SlsColors.ink],
  );
}

abstract final class SlsBreakpoints {
  /// At or above this width: navigation rail, side panels instead of sheets.
  static const double wide = 900;
  static const double medium = 600;
}

/// Motion tokens. Use [SlsMotion.of] so "reduce motion" turns them off.
abstract final class SlsDurations {
  static const Duration fast = Duration(milliseconds: 150);
  static const Duration normal = Duration(milliseconds: 250);
  static const Duration slow = Duration(milliseconds: 420);
}

abstract final class SlsCurves {
  static const Curve standard = Curves.easeOutCubic;
  static const Curve emphasized = Curves.easeOutBack;
}

/// Durations scaled by the platform's reduce-motion setting.
class SlsMotion {
  const SlsMotion._(this.reduced);
  final bool reduced;

  static SlsMotion of(BuildContext context) =>
      SlsMotion._(MediaQuery.maybeDisableAnimationsOf(context) ?? false);

  Duration get fast => reduced ? Duration.zero : SlsDurations.fast;
  Duration get normal => reduced ? Duration.zero : SlsDurations.normal;
  Duration get slow => reduced ? Duration.zero : SlsDurations.slow;
}

/// Minimum touch target (Material / WCAG 2.5.8).
const double kMinTarget = 48;
