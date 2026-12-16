# Smart Label System — نظام الملصقات الذكي

Label designer for **Windows + Android** (Flutter), first target printer Zebra TLP 2844 (EPL2).
Offline-first, no paid services.

**Status: Phase 3 (variable data, import, batch printing, offline assistant, redesign) — printing
not yet verified on a real printer.** Phase 1 editor/templates/database, Phase 2 EPL2/ZPL printing
pipeline and transports, and in Phase 3: `{{field|step}}` variable data (serials, Gregorian/Hijri
dates, GS1 check digit), CSV/XLSX/JSON import with column mapping, batch printing with per-record
checks, an offline rule-based design assistant, and the "Ink & Thermal" design system with bundled
IBM Plex Sans Arabic.

Docs: [`docs/PHASE3_REPORT_AR.md`](docs/PHASE3_REPORT_AR.md) (pending hardware checks),
[`docs/design/DESIGN_SYSTEM.md`](docs/design/DESIGN_SYSTEM.md),
[`docs/PHASE2_REPORT_AR.md`](docs/PHASE2_REPORT_AR.md) (TLP 2844 hardware checklist),
[`docs/printing/EPL2_NOTES.md`](docs/printing/EPL2_NOTES.md),
[`docs/PHASE1_REPORT_AR.md`](docs/PHASE1_REPORT_AR.md),
[`docs/PHASE0_ENGINEERING_REPORT_AR.md`](docs/PHASE0_ENGINEERING_REPORT_AR.md) and the ADRs in
[`docs/adr/`](docs/adr/).

## Layout (Dart pub workspace)

| Path | What |
|---|---|
| `packages/sls_core` | units (0.01 mm ints), `LabelDocument` model, validation, JSON schema `sls.label/v1` + migrations, `.slabel` package |
| `packages/sls_layout` | command-based editor engine, bounded undo/redo, snapping & smart guides, variable data (`{{field\|step}}`, serials, dates/Hijri, check digits), template catalog |
| `packages/sls_printing` | pure-Dart printing engine: EPL2 + ZPL builders, 1-bit raster (threshold, Floyd–Steinberg), bar code/QR encoding, hybrid planner, batch planner, encoders, TCP 9100 transport |
| `packages/sls_transport_windows` | Windows spooler RAW (`win32` FFI: EnumPrinters/OpenPrinter/StartDocPrinter "RAW"/WritePrinter) and COM ports |
| `packages/sls_transport_android` | Kotlin plugin: USB host, printer class 7 / Zebra VID 0x0A5F, bulk OUT |
| `packages/sls_integration` | neutral contracts `ProductDto`, `InvoiceLabelDto` |
| `packages/sls_import` | CSV (encoding/delimiter detection, Windows-1256), XLSX, JSON importers and column mapping |
| `packages/sls_assistant` | offline assistant: Arabic/English intent parser, design generator, design advisor, provider interface (no cloud bundled) |
| `app/` | Flutter app: drift DB, repositories, autosave, backup, Riverpod, go_router, feature-sliced UI on the design system (`core/theme`, `designsystem/`) |

## Develop

```bash
flutter pub get              # at the repo root (resolves the whole workspace)
./tool/test_all.sh           # analyze + all tests
cd app && flutter run -d windows   # or an Android device
```

Regenerate code after changing tables or ARB files:

```bash
cd app && dart run build_runner build && flutter gen-l10n
dart run drift_dev schema dump lib/data/db/database.dart drift_schemas/
```

CI (`.github/workflows/ci.yml`) runs analyze + tests, then builds the Android APK and the Windows
release on `windows-latest`.

## License

MIT — see [`LICENSE`](LICENSE). Copyright (c) 2026 cto-drs.
