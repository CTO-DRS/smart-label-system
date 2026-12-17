# Smart Label System — نظام الملصقات الذكي

Label designer for **Windows + Android** (Flutter), first target printer Zebra TLP 2844 (EPL2).
Offline-first, no paid services.

**Status: v0.4.0 pre-release (v0.5.0 in progress) — nothing is verified on a real printer or phone yet.**
Download: [Releases](https://github.com/CTO-DRS/smart-label-system/releases) —
`SmartLabel-Setup-<version>.exe` (Windows installer, per-user, unsigned: SmartScreen shows
"More info → Run anyway") and the Android APK.

**Which Android file? / أي نسخة أحمّل؟** From v0.5.0 the APK is split per CPU (ABI), so each
download is much smaller than the old universal APK (117 MB in v0.4.0, mostly ML Kit native
libraries for three ABIs):
- `SmartLabel-arm64-v8a.apk` — **almost every phone from the last ~7 years. Pick this one.**
- `SmartLabel-armeabi-v7a.apk` — old or very cheap 32-bit phones only (if arm64 says "app not installed").
- `SmartLabel-x86_64.apk` — emulators and the rare Intel/AMD Android device.
CI also builds `SmartLabel-universal.apk` (all three ABIs) as a separate artifact.
Check downloads against `SHA256SUMS.txt`. Details: [`docs/RELEASE_0.5.0_AR.md`](docs/RELEASE_0.5.0_AR.md).

What v0.4.0 has: a real Windows installer; any printer (TSPL, ZPL, EPL2, CPCL, ESC/POS encoders
plus a Windows/system-driver mode, add-printer flow with detection and test label); a smart
question wizard with scored layout variants; offline guidance and help; a product library with
CSV/Excel import; camera bar code scan (Android); a usability pass (Ctrl+K palette, shortcuts,
crash recovery, undo); **LAN print** (a Windows PC shares its printers with phones by PIN/QR,
off by default); and **photo-to-label OCR** on Android (Latin text and bar codes only — ML Kit has
no Arabic model). **v0.5.0 (in progress):** per-ABI APKs and **Bluetooth Classic (SPP) printing on
Android** (paired devices + discovery, name-based low-confidence detection, test & confirm; BLE-only
printers not supported). Earlier phases: editor/templates/database, EPL2/ZPL pipeline, variable data
(`{{field|step}}`, serials, Hijri dates), CSV/XLSX/JSON import, batch printing, offline assistant,
the "Ink & Thermal" design system.

Docs: [`docs/RELEASE_0.4.0_AR.md`](docs/RELEASE_0.4.0_AR.md) (release notes, known limits,
hardware checklists), [`docs/WINDOWS_INSTALL_AR.md`](docs/WINDOWS_INSTALL_AR.md),
[`docs/printing/PRINTER_SUPPORT_AR.md`](docs/printing/PRINTER_SUPPORT_AR.md),
[`docs/PHASE3_REPORT_AR.md`](docs/PHASE3_REPORT_AR.md),
[`docs/PHASE2_REPORT_AR.md`](docs/PHASE2_REPORT_AR.md) (TLP 2844 hardware checklist),
[`docs/design/DESIGN_SYSTEM.md`](docs/design/DESIGN_SYSTEM.md), and the ADRs in
[`docs/adr/`](docs/adr/) (0010 printers, 0011 wizard/guidance, 0012 library/scan/usability,
0013 LAN print/OCR, 0014 Bluetooth + split APK).

## Layout (Dart pub workspace)

| Path | What |
|---|---|
| `packages/sls_core` | units (0.01 mm ints), `LabelDocument` model, validation, JSON schema `sls.label/v1` + migrations, `.slabel` package |
| `packages/sls_layout` | command-based editor engine, bounded undo/redo, snapping & smart guides, variable data (`{{field\|step}}`, serials, dates/Hijri, check digits), template catalog |
| `packages/sls_printing` | pure-Dart printing engine: TSPL/ZPL/EPL2/CPCL/ESC-POS encoders, 1-bit raster (threshold, Floyd–Steinberg), bar code/QR encoding, hybrid planner, batch planner, printer detection, TCP 9100 transport |
| `packages/sls_transport_windows` | Windows spooler RAW (`win32` FFI: EnumPrinters/OpenPrinter/StartDocPrinter "RAW"/WritePrinter) and COM ports |
| `packages/sls_transport_android` | Kotlin plugin: USB host, printer class 7 / Zebra VID 0x0A5F, bulk OUT |
| `packages/sls_integration` | neutral contracts `ProductDto`, `InvoiceLabelDto` |
| `packages/sls_import` | CSV (encoding/delimiter detection, Windows-1256), XLSX, JSON importers and column mapping |
| `packages/sls_assistant` | offline assistant: Arabic/English intent parser, design generator, design advisor, wizard, guidance, product fill, command palette search, OCR → label mapping (no cloud bundled) |
| `packages/sls_lan` | LAN print protocol (pure Dart): PIN/QR pairing, bearer tokens, rate limits, job schema, `dart:io` host and client |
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

CI (`.github/workflows/ci.yml`) runs analyze + tests, then builds the Android APKs (universal and
`--split-per-abi`: arm64-v8a, armeabi-v7a, x86_64, with `SHA256SUMS.txt` and a size table in the
job summary), the Windows
release and the Inno Setup installer on `windows-latest`, and smoke-tests a silent install/uninstall.

## License

MIT — see [`LICENSE`](LICENSE). Copyright (c) 2026 cto-drs.
