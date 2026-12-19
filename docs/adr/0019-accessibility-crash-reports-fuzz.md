# ADR 0019 — Accessibility, local crash reports, fuzz-tested importers (v0.5.0)

**Status:** accepted (software). Verified with widget tests, Flutter's
accessibility guideline matchers and seeded fuzz tests. Not yet checked with
a real screen reader (TalkBack, Narrator, VoiceOver) or by a low-vision user.

## Context
Shop staff include older users and people with low vision; Windows and
Android both let users raise the text size or turn on high contrast. The app
also had no record of crashes on a customer's machine, and its importers had
only example-based tests although they read whatever file a user picks.
Everything must stay free and offline, with no third-party SDK.

## Decision — accessibility
1. **High contrast** (Settings → «إمكانية الوصول» → «تباين عالٍ», off by
   default): `SlsPalette.highContrastLight/Dark` (near-black/white text and
   outlines, darker/brighter accents, all text pairs ≥ 7:1, WCAG AAA, checked
   in `test/v050f/a11y_test.dart`), visible card and button outlines and bold
   text. The same themes are passed as `highContrastTheme` /
   `highContrastDarkTheme`, so the OS high-contrast switch also applies them.
2. **Text size:** «النظام» (default) follows the OS text scale, **capped at
   200%**; or a fixed 100/130/160/200%. The fixed-height bottom bar caps its
   own labels at 130%; everything else follows the full scale. Overflows
   found at 200% were fixed (home tiles drop their decorative icon, template
   card size label, tour card on two rows, printer pill, print options).
3. **Screen readers:** every icon-only button has an Arabic tooltip/label
   (back buttons use the platform's «رجوع»); the label canvas exposes one
   semantics node per visible element at its on-screen rectangle
   («نص: حليب طازج», «باركود: 628…», selected state, tap = select) without
   changing pointer editing; each print-queue job reads as one summary
   («مهمة طباعة …، قيد الطباعة، 40 من 240») followed by its buttons.
4. **Tests:** `large_text_test.dart` lays out home, library, print, wizard and
   settings at `textScaler` 2.0 on a phone and a desktop window, normal and
   high contrast, scrolling each screen, and fails on any overflow;
   `a11y_test.dart` runs `androidTapTargetGuideline`,
   `labeledTapTargetGuideline` and `textContrastGuideline` on seven screens in
   both themes.

## Decision — local crash reports
1. `CrashReporter.install()` hooks `FlutterError.onError` (still calling the
   previous handler) and `PlatformDispatcher.onError`; `bootstrap` runs the
   whole start-up in `runZonedGuarded`.
2. Each report is **scrubbed before it is stored** (`scrubCrashText`): quoted
   strings, Arabic text, e-mail addresses, URLs, file paths (Windows, UNC,
   POSIX, `file://`), IPv4/IPv6 addresses and digit runs of 6+ (barcodes,
   phones) become markers (`‹text›`, `‹ar›`, `‹path›`, `‹ip›`, `‹n›`). Code
   locations (`package:…dart:12:3`) and type names stay. Message ≤ 1000
   characters, stack ≤ 40 lines.
3. Stored in `<Documents>/SmartLabel/crash_reports.json`, **last 20 only**
   (rotating), written synchronously and atomically; a damaged file reads as
   empty.
4. Settings → «التشخيص»: opt-out switch (on by default because nothing leaves
   the device) and «تقارير الأعطال»: read a report, **save it to a file** or
   **copy it** to paste into a message, or delete all. Nothing is sent
   anywhere. A native share sheet would need `share_plus`; not added in this
   chunk to avoid a new native plugin before the builds are verified.

## Decision — fuzz tests and the bugs they found
Seeded (reproducible) property tests: random bytes, magic headers (zip, OLE2,
BOMs) with random tails, truncation at every 4%, bit flips, huge fields,
unterminated quotes, 5 000 columns, 200 000 blank lines, Windows-1256,
UTF-16, mixed RTL marks, deep JSON nesting, zip bombs, CSV formula injection.
Each importer/parser may only throw its own typed error (shown to the user in
Arabic through `friendlyError`) and must finish within 5 s (20 s for a 60 MB
zip bomb). Packages: `sls_import/test/fuzz_test.dart`,
`sls_core/test/fuzz_test.dart` (`.slabel`, document JSON),
`sls_team/test/fuzz_test.dart` (sync bundles, including a forged checksum so
records are parsed); app: `test/v050f/fuzz_import_test.dart` (import entry
points, backup restore).

Bugs found and fixed:
- A UTF-8 BOM followed by invalid bytes threw `FormatException` → decoded
  with replacement characters.
- Damaged XLSX XML (`XmlParserException`) and the archive size limit
  (`ArchiveLimitException`) escaped the importer → `ImportException(xlsx.corrupt)`.
- Nested JSON values were stored uncapped → capped at 4 000 characters like
  other cells.
- The product library CSV export did not neutralise formula cells → cells
  starting with `= + - @ tab CR` get a leading `'`; import removes it again.
- Import errors were shown as raw codes (`فشلت العملية: xls.not_ole2`) →
  seven plain Arabic messages (too large, damaged, unsupported, no data, too
  many columns, newer version, failed integrity check).

## Consequences
- No telemetry: crash data reaches the developers only if a user sends it.
- Screen-reader wording is tested as strings; how it sounds in TalkBack or
  Narrator still needs a person (A11Y-1…A11Y-3 below).

## Hardware / human checks (open)
- **A11Y-1** TalkBack on a real Android phone: home, editor canvas (select an
  element by double-tap), print queue.
- **A11Y-2** Narrator on Windows 10/11 with the OS high-contrast theme on.
- **A11Y-3** Phone with system font size at maximum: home, library, print,
  wizard, settings readable without clipping.
- **CRASH-1** Force an error on a real device; confirm the report appears,
  contains no label text or path, and saves to a file.

## Licences
All code is the project's own (MIT). Flutter accessibility APIs and matchers
(BSD-3-Clause). No new dependencies.
