# ADR 0017 — GS1 symbols, template gallery and library binding, scale labels, expiry alerts (v0.5.0)

**Status:** accepted (software). The GS1 symbols were decoded with
zxing-cpp from rendered bitmaps (all five test messages read back as `]C1` /
`]d2` with GS separators). Nothing here has been printed on a real printer,
scanned at a real till or shown as a notification on a real phone.

## Context
Saudi shops print expiry and batch on food and medicine, weigh produce on
scales that print variable-measure EAN-13, and keep products in the library
(ADR 0012) without a link to the label they are printed with. Built-in
templates were few and in English-first layouts.

## Decision — GS1 (engines pure Dart)
1. **Element strings in `sls_core`.** AIs (01) GTIN with check digit, (10)
   batch, (11)/(13)/(15)/(17) YYMMDD, (21) serial, (310n) net weight kg,
   (392n) price; formats and `separatorRequired` from the GS1 AI dataset
   (ref.gs1.org/ai). Dates use the century rule of the GS1 General
   Specifications R26.0 §7.12 and DD=00 for the last day of the month
   (§3.4.2). FNC1 goes after a variable-length element only when another
   follows (§7.8.3, §7.8.6, Table 7-6).
2. **Stored as the bracketed form** `(01)…(17)…(10)…` in a `BarcodeElement`
   (`gs1128`) or a `QrElement` with `symbology: gs1DataMatrix` (serialized
   only when not QR, so 0.4.x documents and hashes are unchanged).
3. **Encoders in `sls_printing`.** Own Code 128 codeword encoder for GS1-128
   (Start C, FNC1, subset C/B switching, ≤48 data characters, §2.6.10).
   GS1 DataMatrix through `barcode` 2.2.9 (Apache-2.0)
   `DataMatrixEncoder.fnc1()/ascii()` (ECC 200, §7.8.4). The editor's element
   renderer now draws with `encodeMatrix`, the same encoder the print path
   uses, and the inspector has a «QR / GS1 DataMatrix» switch (data that is
   not a GS1 string becomes the sample `(01)09501101530003`).
4. **Printer commands only where checked against the manuals:** ZPL `^BC`
   with `>;`/`>8`, `^BX` quality 200 with `_1` FNC1; TSPL `128M` with `!105`,
   `!102`; TSPL `DMATRIX` with `~1`. Everything else is sent as a bitmap.
5. **«منشئ باركود GS1»** (/library/gs1) builds (01)(17)(10)(21) as you type,
   fills from a library product and its newest batch, shows Arabic errors,
   previews the GS1-128 or DataMatrix gallery template and opens it in the
   editor.

### Known limits (GS1)
- **No brackets inside values in the bracketed form.** `(` and `)` are in the
  GS1 character set 82, but the bracketed string could not be read back; the
  builder refuses them and the validator reports a syntax error.
- **Square DataMatrix only** (10×10 … 144×144). Rectangular symbols, often
  used on narrow pharmacy labels, are not offered.
- **EPL2 GS1 is a bitmap**: EPL2 has no Data Matrix command, and its
  UCC/EAN-128 command is not used for GS1-128 (only its narrow-bar limits
  are), so both print as raster on EPL2 printers. CPCL and ESC/POS also stay
  bitmap.
- AIs beyond the list above (e.g. (00) SSCC, (02), (37), (400)) are not
  supported yet.

## Decision — template gallery and library binding
1. `TemplateGallery` (`sls_layout`): 13 Arabic right-to-left designs at 26
   stock sizes (price, food with expiry, pharmacy, shelf, shipping, asset,
   scale, jewelry, clothing, QR menu, GS1-128 logistics, GS1 DataMatrix
   pharma, bakery), ids `g_<design>_<w>x<h>`, IBM Plex Sans Arabic (SIL OFL).
   Search folds Arabic letters (hamza forms, ta marbuta, alef maqsura,
   diacritics).
2. «معرض القوالب» (/templates/gallery): search, size filter, «ساعدني أختار»
   (the wizard), and a picker mode that returns the template id.
3. **Schema v5:** `products.default_template_id`, `product_batches` (expiry,
   batch, quantity; cascade on product delete; index on expiry); gallery
   categories seeded on upgrade.
4. **«اطبع بالقالب»** in the library: the product's template (or a gallery
   pick, then remembered), `MergeEngine.prefill` with the product, its newest
   batch and the GS1 string → a new design → /print/:id. `prefill` fills only
   bound fields present in the record and **keeps the bindings**, so the
   design still works for batch printing. The product form has
   «القالب عند الطباعة».
5. Format arguments of `prefix:`/`suffix:`/`default:` keep their spaces
   (`prefix:LOT `); earlier the last step of a spec lost a trailing space.

## Decision — scale labels
- Variable-measure EAN-13, prefixes 20–29 (GenSpecs §2.1.11.4: restricted
  circulation, the split is set by each GS1 member organisation and, in
  practice, the retailer and scale vendor). **The app assumes no layout:** the
  user enters prefix, item digits, weight or price digits, decimals and the
  optional price/weight check digit (§7.9.2–§7.9.4, tested with the Table
  7-15/7-17 examples), saved in settings (`scale.layout`). «ملصق الميزان»
  (/library/scale) says in Arabic that layouts differ by retailer, builds the
  13 digits and the total (weight × price per kg, integer half-up), and opens
  the scale gallery template.

## Decision — expiry alerts
- Pure-Dart `expiry_engine` (`sls_assistant`): calendar-day maths,
  `expired` after the expiry day, `soon` within the lead time (0–365 days,
  default 7), one notice per batch and state.
- «تواريخ الانتهاء» (/library/expiry): expired and expiring soon, lead time,
  add/delete batches, «افحص الآن».
- **Checked at launch and on «افحص الآن» only. There is no background
  scheduling**: nothing runs while the app is closed (no WorkManager, no
  exact alarms, so no extra Android permissions).
- **Android:** `flutter_local_notifications` 19.4.2 (BSD-3-Clause) shows one
  notification per batch and state. `POST_NOTIFICATIONS` is declared and
  asked at run time (Android 13+) only when something is due. The plugin
  README's Gradle setup is applied: core library desugaring with
  `desugar_jdk_libs` 2.1.4; the launcher icon used for notifications is kept
  from resource shrinking.
- **Windows:** notifications stay off (`Platform.isAndroid` guard); the
  expiry page is the alert. The plugin's Windows part
  (`flutter_local_notifications_windows` 1.0.3) is still built because it
  opens its DLL when it registers at start-up; MSVC 14.52 (Visual Studio
  2026) rejects its `<experimental/coroutine>` (STL1011), so
  `windows/CMakeLists.txt` defines `_SILENCE_EXPERIMENTAL_COROUTINE_DEPRECATION_WARNINGS`.
  It also pins `xml ^6.5` while `pdf` needs `^7`: the workspace overrides
  `xml ^7.0.1` (the plugin only uses `XmlBuilder`; a test compiles it).
  Both workarounds go away with a newer plugin major.

## Consequences
- One new plugin (BSD-3-Clause, free, offline). APK sizes are measured by CI.
- Old designs are unchanged; documents with a GS1 DataMatrix element cannot be
  opened by 0.4.x.

## Hardware checks pending
- GS1-1 GS1-128 and GS1 DataMatrix printed on ZPL, TSPL and EPL2 printers
  scan as GS1 (`]C1` / `]d2`) with a 2-D imager at a till.
- GS1-2 A scale label with the store's real layout is read by its POS with
  the right item and price.
- EXP-1 Android 13+ phone: first «افحص الآن» with a due batch asks for the
  permission, shows the notifications once; refusing keeps the list working.
- EXP-2 Windows: the app starts (plugin DLL loads) and the expiry page lists
  the same batches.

## Sources
- GS1 General Specifications, Release 26.0 (2026): §2.1.11.4, §2.6.10,
  §3.4.2, §7.8.3–§7.8.6, §7.9.2–§7.9.4, §7.12 — https://ref.gs1.org/standards/genspecs/
- GS1 Application Identifiers dataset — https://ref.gs1.org/ai/
- flutter_local_notifications 19.4.2 README (Gradle setup, permissions) —
  https://pub.dev/packages/flutter_local_notifications/versions/19.4.2
- Android: notification runtime permission —
  https://developer.android.com/develop/ui/views/notifications/notification-permission
- MSVC 14.51+ hard deprecation of `<experimental/coroutine>` (STL1011) and its
  escape macro — https://github.com/microsoft/STL/pull/5804 ,
  https://learn.microsoft.com/en-us/cpp/porting/features-deprecated-in-visual-studio
- The same failure reported for this plugin —
  https://github.com/MaikuB/flutter_local_notifications/issues/2777
- barcode 2.2.9 (Apache-2.0) — https://pub.dev/packages/barcode
- zxing-cpp (Apache-2.0), used only to verify symbols — https://github.com/zxing-cpp/zxing-cpp
