# ADR 0012 — Product library, camera scan and the usability pass (v0.4.0)

**Status:** accepted (software). Camera scanning has only been tested with a
fake scanner. Not yet tried on a real Android phone or with real shop users.

## Context
ADR 0011 helps a beginner make a first label. The next friction is
repetition. A shop prints the same few hundred products again and again, and
retyping the name, price and bar code each time is slow and causes mistakes.
Day-to-day use also needs the small things desktop users expect: a fast way
to find anything, keyboard shortcuts, drag and drop, nothing lost when the
app closes, and a way to undo a delete. The top priority for v0.4.0 is still
ease of use.

## Decision
1. **A local product library (schema v4).** The `products` table has existed
   since schema v1. v4 adds `expiryDays`, `notes`, `imageAssetId` (a
   content-addressed asset) and `updatedAt`, plus an index on the bar code
   for scan lookups (migration `from < 4`, tested with the generated v3→v4
   schema). `ProductRepository` audits every change. Search matches name,
   SKU or bar code. `/library` («مكتبة المنتجات») supports add/edit with
   inline validation, refuses a duplicate bar code (and names the product
   that already has it), multi-select delete with «تراجع», import from
   CSV/XLSX/XLS/JSON via the existing table mapping (rows that fail
   validation are skipped and counted), CSV export, and batch printing of
   the selected products with a chosen design.
2. **Fill a design from a product.** `fillFromProduct` (pure, in
   `sls_assistant`) maps an element to a product field from its binding
   field or its name, in Arabic or English after normalization (`اسم`,
   `سعر`, `باركود`, `صلاحية`…). Bindings are kept, so batch printing still
   works. A bar code element takes the product code only when the code is
   valid for its symbology. «املأ من منتج» in the editor menu and the
   wizard open `ProductPicker`, which has search and, on Android, scan.
3. **Camera scan through an interface.** `BarcodeScanner` is a Riverpod
   provider. `CameraBarcodeScanner` pushes `ScanPage`. Tests and screenshots
   override it with a fake. `ScanPage` takes a `preview` widget in place of
   the camera and always offers «أدخل الرقم يدوياً». Every scan is looked up
   in the library first. A hit fills the whole design (editor), returns at
   once (picker), or goes into the search field (library). A miss sets only
   the bar code, or opens «أضف منتجاً» with the code filled in. Windows has
   no camera flow: `available` is false, the scan buttons are hidden, and
   the data fields are the manual entry.
4. **mobile_scanner 7.5.1 (BSD-3-Clause).** It is maintained and
   permissively licensed, and it supports CameraX on Android. We use the
   default **bundled** ML Kit model (`com.google.mlkit:barcode-scanning`).
   Decoding runs on the device, needs no network, no key and no Google Play
   Services, and costs nothing. The bundled model adds a few MB to the APK.
   The model is Google's ML Kit and falls under Google's ML Kit terms, not
   BSD. This is recorded here so it is not mistaken for part of the BSD
   package. The camera permission is declared with
   `android.hardware.camera` `required="false"`, so devices without a camera
   can still install the app. Formats: EAN-13/8, UPC-A/E, Code 128, Code 39,
   QR. `desktop_drop` 0.8.4 (Apache-2.0) handles file drops on Windows.
5. **Open Food Facts is off by default.** Looking up an unknown code online
   is an opt-in setting (`offLookup`, Settings → input). When it is off, a
   scan never leaves the device. When it is on, only the bar code is sent
   (OFF API v3 product endpoint, our own User-Agent, 8 s timeout). The
   result only suggests a name for the user to confirm. A failure says so
   and never blocks. Request building and parsing are pure and unit-tested;
   the HTTP client sits behind `offClientProvider`.
6. **Command palette (Ctrl+K).** `PaletteSearch` (pure) does normalized
   fuzzy matching over commands, pages, recent files, designs and products.
   It works in Arabic (hamza/alef forms, taa marbuta, Arabic digits) and
   English. With an empty query, only commands, pages and recent files show.
   Arrow keys move the selection, Enter runs the item, Esc closes. Using the
   palette feeds guidance mastery (`palette`).
7. **Global shortcuts.** Ctrl+K palette, Ctrl+N new label, Ctrl+O open,
   Ctrl+P print last. They are read from `HardwareKeyboard`, so they work
   whatever has focus. In the editor, Ctrl+P prints the open design and
   Ctrl+S saves now. When a text field has focus, editor shortcuts never
   fire. On Windows, dropped files go through the same `FileOpener` as
   Ctrl+O: `.slabel` opens a design, CSV/Excel/JSON becomes a data source,
   and an image is inserted into the open design. Opened files are listed
   in «الملفات الأخيرة».
8. **Behaviour change: Shift+arrow nudges 10 mm (was 0.1 mm).** The fine
   step moved to **Alt+arrow (0.1 mm)**. A plain arrow is still 1 mm. Most
   design tools use Shift for the big step, and a 0.1 mm Shift step made
   moving across a label tediously slow. Anyone used to v0.3 will notice the
   change. The help article, the shortcut list and the `EditorShortcuts`
   doc comment have been updated, and a widget test pins all three steps.
9. **Nothing lost on close.** `RecoveryJournal` saves the newest document
   in one settings row (`editor.recovery`) 300 ms after each change. Once
   autosave has stored that same document, the row is cleared. A row still
   there at the next launch, and different from the stored design, shows the
   inline «استعادة آخر تعديل غير محفوظ؟» banner on Home. «استعد التعديل»
   writes it back as a `restore` revision and opens it. «تجاهل» clears the
   row. An unreadable journal is dropped silently.
10. **Required fields block printing kindly.** `TextElement.required`
    (inspector switch) marks a field that must not print empty.
    `ensureRequiredFilled` runs before printing from the editor (button and
    Ctrl+P) and on the print page. For batches, `ensureRecordsFilled` counts
    the records that leave a required field empty. Each case opens a dialog
    that names the empty fields, and nothing is sent. The same fact feeds
    the guidance rule from ADR 0011, which was previously fed only by tests.
11. **Small usability items.** Delete in the editor and the library shows a
    snack bar with «تراجع». «اطبع آخر ملصق» is on Home and in the palette.
    The length unit can be mm or inches (stored in hundredths of a mm as
    always; ADR 0002). Printer delete asks for confirmation. A help article
    covers each new screen.

## Consequences
- The library and scan flows are covered by widget tests with a fake
  scanner (`app/test/v040/`). The engines are covered by pure tests in
  `sls_assistant` and `sls_import`. The camera itself, ML Kit decoding and
  real OFF responses have not been tested on a device.
- The APK grows by the bundled ML Kit model and CameraX. Switching to the
  unbundled model (`dev.steenbakker.mobile_scanner.useUnbundled=true`)
  would shrink the APK but would need Play Services and a first-use
  download, so it is not done.
- A product write made while a page is watching the products table does not
  complete inside `tester.runAsync`. Tests seed products before pumping the
  app.
- Product subtitles wrap each part in a left-to-right isolate, so price and
  currency stay together in Arabic layout.

## Next
- **LAN printing:** discover network printers (mDNS / port 9100 probe) and
  print to them without manual IP entry.
- **OCR:** read a product name and price from a photo of an existing label
  or invoice into the library, on the device.
