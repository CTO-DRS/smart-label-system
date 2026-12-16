# Design system — "Ink & Thermal"

Decision record: [ADR 0009](../adr/0009-ink-thermal-design-system.md).
Code: `app/lib/core/theme/` (tokens, palette, typography, theme) and
`app/lib/designsystem/` (shared components). Widgets take every value below
from those files; nothing is hard-coded in feature code.

## 1. Idea
Deep **ink** surfaces, **one** electric accent (a teal→lime gradient) for the
single most important action on a screen, and warm **thermal paper** wherever a
label is shown — so a preview looks like what comes out of a direct-thermal
printer. Arabic first (RTL), Latin equally supported.

## 2. Colour tokens (`SlsColors`)
| Token | Hex | Use |
|---|---|---|
| `ink` | `#0B0E13` | darkest surface, shadow tint |
| `ink2` | `#151A22` | light-theme inverse surface |
| `graphite` | `#29313D` | dividers on ink |
| `teal` | `#12D6C4` | dark-theme primary, gradient start |
| `lime` | `#B6F23C` | dark-theme secondary, gradient end |
| `tealDeep` | `#00695F` | light-theme primary (AA on light surfaces) |
| `amber` | `#FFB547` | warnings / tertiary (dark) |
| `paper` | `#FBF8F0` | thermal paper: every label preview and the editor canvas |
| `paperEdge` | `#E9E3D3` | paper border / tear edge |
| `selection` | `#2F80FF` | editor selection |
| `guide` | `#FF3D7F` | smart guides |

Gradients: `SlsGradients.accent` (teal→lime, bottom-start→top-end, flips with
RTL) — only for the create button, the hero and primary call-to-action;
`SlsGradients.inkGlow` for dark hero backgrounds.

Schemes (`SlsPalette.light` / `.dark`) are hand-written `ColorScheme`s, not
seed-generated. Light: surface `#F6F4EF`, on-surface `#11151C`, primary
`tealDeep`. Dark: surface `#0E1218`, on-surface `#E8ECF1`, primary `teal`.

## 3. Typography
- Family: **IBM Plex Sans Arabic** (OFL, bundled in `app/assets/fonts`,
  Regular 400 / Medium 500 / SemiBold 600 / Bold 700). It covers Latin, so both
  scripts share one rhythm.
- Also the **default font of label text** (elements without an explicit font),
  so editor, preview and print raster shape Arabic the same on every device.
- Scale (`SlsType.textTheme`, size / weight / line height): display 52·42·34
  bold; headline 30·26 bold, 22 semibold; title 20·16·14 semibold; body 16·14
  regular at 1.5; bodySmall 12 (muted); label 14 semibold, 12 medium, 11 medium
  (muted).
- **No letter spacing** anywhere — tracking breaks Arabic joining.

## 4. Space, radius, elevation
- Space (`SlsSpace`): 2 · 4 · 8 · 12 · 16 · 24 · 32 · 48.
- Radius (`SlsRadius`): sm 10 · md 16 · lg 22 · xl 28 · pill 999.
- Elevation (`SlsElevation`): `low` (blur 10, y 3, ink 10 %) for cards that
  lift; `high` (blur 30, y 14, 22 % + a 6 px contact shadow) for floating bars,
  sheets and the hero label.

## 5. Shell and layout
- Breakpoints: `medium` 600 dp, `wide` 900 dp.
- **Phone (< 900 dp):** content under a floating frosted bar (`GlassSurface`,
  blur 16, falls back to a solid translucent surface when blur is 0) with five
  destinations — Home, Templates, Data, Printers, Settings — and a raised
  gradient "+" in the middle that opens the create sheet.
- **Wide (≥ 900 dp, Windows/tablets):** `NavigationRail` with the same create
  button on top; editors show side panels instead of bottom sheets.
- Components (`app/lib/designsystem/`): `PageHeader`, `SlsCard`, `IconBadge`,
  `StatusPill`, `SpecChip`, `SectionHeader`, `EmptyState`, `LabelSizeGlyph`,
  `LabelPreview` (real render on paper), `PaperRollPreview` (hero: label coming
  off a roll with a tear edge).
- Home: hero paper roll with the latest design, search, bento quick actions,
  template carousel, recent designs with live thumbnails.

## 6. Motion
- Durations (`SlsDurations`): fast 150 ms, normal 250 ms, slow 420 ms.
- Curves (`SlsCurves`): standard `easeOutCubic`; emphasized `easeOutBack`
  (only for the hero tilt and the create button).
- Always read durations through `SlsMotion.of(context)`: when the OS asks to
  reduce motion (`MediaQuery.disableAnimations`) every duration becomes zero.
- Canvas `Hero` from list thumbnail into the editor.

## 7. Accessibility
- Contrast: text/background pairs of both schemes meet WCAG AA (≥ 4.5:1 body
  text); enforced by `app/test/theme/contrast_test.dart`.
- Touch targets ≥ 48 dp (`kMinTarget`).
- Icon-only buttons carry tooltips/semantic labels; status is never colour
  alone (pills have text).
- RTL is the default; directional icons and gradients use `Directional`/
  `AlignmentDirectional` so they mirror in LTR.
- Text scales with the system setting; layouts are tested at phone and desktop
  sizes.

## 8. Guarding the look
- Home goldens, light and dark (`app/test/golden/`), with a tolerant comparator
  (≤ 2 % differing pixels) so anti-aliasing differences between machines do not
  fail CI while layout regressions do.
- Optional real-render screenshot harness (`app/test/screenshots/`), skipped
  unless `SLS_SHOTS_DIR` is set.
