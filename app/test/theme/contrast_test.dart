import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:sls_app/core/theme/palette.dart';
import 'package:sls_app/core/theme/tokens.dart';

/// WCAG 2.x relative luminance contrast ratio.
double contrast(Color a, Color b) {
  double lum(Color c) {
    double ch(double v) => v <= 0.03928 ? v / 12.92 : math.pow((v + 0.055) / 1.055, 2.4).toDouble();
    return 0.2126 * ch(c.r) + 0.7152 * ch(c.g) + 0.0722 * ch(c.b);
  }

  final la = lum(a), lb = lum(b);
  return (math.max(la, lb) + 0.05) / (math.min(la, lb) + 0.05);
}

void main() {
  for (final (name, c) in [('light', SlsPalette.light), ('dark', SlsPalette.dark)]) {
    group('$name palette meets WCAG AA (4.5:1) for text', () {
      final pairs = <String, (Color, Color)>{
        'onSurface/surface': (c.onSurface, c.surface),
        'onSurfaceVariant/surface': (c.onSurfaceVariant, c.surface),
        'onSurface/containerLow': (c.onSurface, c.surfaceContainerLow),
        'onSurface/containerHigh': (c.onSurface, c.surfaceContainerHigh),
        'onSurfaceVariant/containerHigh': (c.onSurfaceVariant, c.surfaceContainerHigh),
        'onPrimary/primary': (c.onPrimary, c.primary),
        'onPrimaryContainer/primaryContainer': (c.onPrimaryContainer, c.primaryContainer),
        'onSecondary/secondary': (c.onSecondary, c.secondary),
        'onSecondaryContainer/secondaryContainer': (c.onSecondaryContainer, c.secondaryContainer),
        'onTertiary/tertiary': (c.onTertiary, c.tertiary),
        'onError/error': (c.onError, c.error),
        'onErrorContainer/errorContainer': (c.onErrorContainer, c.errorContainer),
        'onInverseSurface/inverseSurface': (c.onInverseSurface, c.inverseSurface),
        'primary/surface (links, selected text)': (c.primary, c.surface),
      };
      pairs.forEach((k, v) {
        test(k, () => expect(contrast(v.$1, v.$2), greaterThanOrEqualTo(4.5), reason: k));
      });
    });
  }

  test('ink text on both ends of the accent gradient', () {
    expect(contrast(SlsColors.ink, SlsColors.teal), greaterThanOrEqualTo(4.5));
    expect(contrast(SlsColors.ink, SlsColors.lime), greaterThanOrEqualTo(4.5));
  });

  test('ink text on thermal paper', () {
    expect(contrast(SlsColors.ink, SlsColors.paper), greaterThanOrEqualTo(7));
  });

  test('contrast() matches known values', () {
    expect(contrast(Colors.black, Colors.white), closeTo(21, 0.01));
    expect(contrast(Colors.white, Colors.white), closeTo(1, 0.001));
  });
}
