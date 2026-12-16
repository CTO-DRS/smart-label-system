# ADR 0009 — "Ink & Thermal" design system

**Status:** accepted. Details and token tables: [`docs/design/DESIGN_SYSTEM.md`](../design/DESIGN_SYSTEM.md).

## Context
Phase 1/2 used a seed-generated Material 3 scheme and the platform font. On
Android the Arabic shaping differed between devices, the UI had no identity,
and the print raster could use a different font from the editor.

## Decision
- One token source: `app/lib/core/theme/tokens.dart` (space, radius,
  elevation, colours, gradients, breakpoints, motion). Widgets never hard-code
  these values.
- Hand-tuned light and dark `ColorScheme`s (`palette.dart`): deep ink, one
  teal→lime accent used sparingly, warm "thermal paper" for every label
  preview. Text/background pairs are checked for WCAG AA in
  `app/test/theme/contrast_test.dart`.
- Bundled **IBM Plex Sans Arabic** (OFL, 4 weights) for the whole UI *and* as
  the default font of label text, so the editor preview and the print raster
  shape Arabic identically on every device.
- Adaptive shell: floating frosted bar with a raised create button on phones
  (< 900 dp), navigation rail on wide screens.
- Motion through `SlsMotion.of(context)`, which drops to zero when the OS asks
  to reduce motion.
- Home goldens (light/dark) guard the look with a 2 % pixel tolerance for
  anti-aliasing differences between machines.

## Consequences
- **Label output changed:** text elements without an explicit font now raster
  with Plex instead of the platform font. Widths and line breaks of existing
  designs may move slightly; this must be checked on the printer.
- App size grows by the four font files (~0.9 MB).
