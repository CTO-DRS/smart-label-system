# ADR 0015 — Arabic OCR with Tesseract, thermal preview and label-size suggestion (v0.5.0)

**Status:** accepted (software). Nothing here has run on a real phone or
printer. The Kotlin OCR plugin is compile-checked and built by CI; the Dart
side is tested against a fake method channel and a fake HTTP server. Printing
results (dot positions, clipping, sizes) are computed, not measured on paper.

## Context
- ADR 0013 shipped photo-to-label with Google ML Kit text recognition v2. Its
  bundled models cover Latin, Chinese, Devanagari, Japanese and Korean; there
  is **no Arabic model**, so Arabic shelf labels could not be read.
- The print dialog showed one 1-bit bitmap (ADR 0007): bitmap blocks plus an
  app rendering of the native elements. Users could not see which dots the
  printer draws itself, nor what falls off the stock or the print head.
- Users pick a stock size by habit; a design is often printed larger than it
  needs to be, or shrunk until a bar code no longer scans.

## Decision — OCR engine
1. **Tesseract via Tesseract4Android 4.9.0** (Apache-2.0; bundles Tesseract
   OCR 5.5.1, Leptonica 1.85.0, libjpeg, libpng; Android 5.0+), in our own
   plugin `sls_ocr_android` (Kotlin, worker thread, EXIF rotation, ≤ 2400 px,
   `RIL_TEXTLINE` text/box/confidence with the `RIL_BLOCK` index). Source:
   <https://github.com/adaptech-cz/Tesseract4Android> (README, checked
   18 Dec 2026). Tesseract itself is Apache-2.0
   (<https://tesseract-ocr.github.io/tessdoc/Installation.html>).
2. **JitPack dependency.** Tesseract4Android is published on JitPack only
   (README "You can get compiled version … from JitPack.io"). The JitPack
   repository is declared in the plugin and the app **restricted to the group
   `cz.adaptech.tesseract4android`** (`content { includeGroup(…) }`), so no
   other artifact can resolve from it. Risk: JitPack builds on demand and can
   be slow or down; CI treats that as a runner/network failure, not a code
   failure. If the artifact disappears, the fallback is building the AAR
   from the tagged source in CI (README "Building").
3. **Language data downloaded on request, never bundled.** `ara` +
   `eng` from `tessdata_fast` (Apache-2.0), pinned to one commit, with size
   and SHA-256 checked before the `.part` file is renamed (1,432,056 +
   4,113,088 bytes). Nothing is fetched unless the user taps «نزّل». After
   that the engine works offline.
4. **Engine choice in the app:** «تلقائي» (Tesseract when the pack is
   installed, otherwise ML Kit), «لاتيني سريع» (ML Kit only) and
   «عربي + إنجليزي» (Tesseract; enabled once the pack is installed). Bar codes
   still come from the bundled ML Kit bar code model on both paths. Lines
   below the confidence threshold are flagged «ثقة منخفضة — راجع» and counted
   above the result.
5. **APK size impact** (CI run 50137882519 on `da71168`, against chunk A
   run 50133291097 on `4b530a3`):

   | ABI | chunk A | with Tesseract | change |
   |---|---:|---:|---:|
   | arm64-v8a | 45,838,055 B | 53,405,681 B | +7,567,626 B |
   | armeabi-v7a | 38,185,307 B | 43,742,997 B | +5,557,690 B |
   | x86_64 | 49,016,543 B | 57,030,445 B | +8,013,902 B |
   | universal | 122,991,579 B | 144,096,885 B | +21,105,306 B |

## Decision — no OCR on Windows
Tesseract's own install guide lists, for Windows, the installer made by
**UB Mannheim** (a third-party installer of the command-line program and
training tools) and build artifacts from the project's AppVeyor CI. Neither is
a maintained, embeddable library package a Flutter desktop plugin can depend
on. Shipping OCR on Windows would mean building libtesseract + Leptonica in
our own CI and keeping that build alive; with the language data the installer
would grow by an estimated **~20 MB** (estimate, not measured). Photo-to-label
stays Android-only; on Windows the feature stays hidden (`available == false`).
Revisit if a maintained Windows package appears.

## Decision — thermal preview «معاينة حرارية»
1. **No second renderer.** `buildThermalPreview` (pure Dart, `sls_printing`)
   reads the `PrintPlan` that is about to be encoded:
   - bitmap blocks are copied bit for bit, and drawn **after** native items
     because the printer draws graphics last, over what is under them (EPL
     Programming Guide p.34, already the planner's ordering rule);
   - native fills and box edges come from their command geometry
     (`itemRects`), native bar codes from the same encoder the planner and
     encoders use (`encodeLinear` + `linearBars`);
   - resident-font text is drawn by the printer, so its dots are taken from
     the dialog's existing reference render **inside the text cell** and
     shown in their own colour, labelled «تقريبي».
2. **Clipping.** Each visible element's bounds, with the media offsets, are
   compared with the printable label (stock width capped at the head); parts
   past the left/top/right/bottom edge are listed by element with the number
   of dots lost, and the right edge is flagged «past the print head» when it
   also exceeds the head width.
3. **UI.** A toggle in the print dialog and an item in the editor menu (opens
   the dialog on the preview). One rectangle per run of equal dots; an
   `InteractiveViewer` zooms to 40×, and the dot grid appears once a dot is at
   least 6 px on screen. Red bars mark edges that lose content.

## Decision — label-size suggestion «مقاس أنسب»
1. **Engine** (`LabelSizeAdvisor`, pure Dart, `sls_assistant`): each element
   gives a lower bound on a uniform scale factor at the printer's dpi:
   - text: ≥ 7 pt Arabic / 5 pt Latin (the advisor's existing minimums) and
     ≥ 19 / 12 dots tall (EPL2 resident font 1 is a 12-dot cell at 203 dpi,
     EPL Programming Guide p.44), whichever is larger;
   - linear bar codes: modules × the advisor's minimum module (GS1 80 % of
     0.330 mm for EAN/UPC, 0.25 mm otherwise) **rounded up to whole dots**,
     and bars ≥ 5 mm tall;
   - QR: ≥ 3 dots per module.
   Stocks wider than the print head are dropped; of the rest, the smallest by
   area on which the design fits at or above the bound wins. The reason is
   written in Arabic and names the element that sets the limit.
2. **Apply** scales frames, font sizes (0.5 pt steps), stroke widths and
   corner radii by one factor and centres the design on the new stock. In the
   editor it is one undoable step; in the wizard it replaces the picked
   layout and its preview.
3. **Limits.** Bounds are rules of thumb from the sources above, not scanner
   or reader tests; the 1-bit preview and a test print remain the final check.

## Consequences
- Arabic text can be read offline on Android after a one-time ~5.5 MB
  download; per-ABI APKs grow by 5.6–8.0 MB.
- A new external Maven host (JitPack) is in the Android build, limited to one
  group.
- The print dialog can show exactly which dots each command produces and what
  will be cut, without changing what is sent.
- Hardware checks still open: OCR-1…OCR-3 (real Arabic labels), thermal preview
  against a real print (dot positions, clipping at the head), and a real scan
  of bar codes after «طبّق المقاس».
