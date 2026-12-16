# ADR 0010 — Printer-agnostic printing (v0.4.0)

**Status:** accepted (software). Nothing in this ADR is verified on real
hardware yet. User guide (Arabic): [`docs/printing/PRINTER_SUPPORT_AR.md`](../printing/PRINTER_SUPPORT_AR.md).

## Context
Phases 2–3 printed only EPL2 (and EPL2 raster) to Zebra-class printers. Shops
own TSC, Xprinter, Epson receipt, Brother QL, DYMO and unknown printers. A
user cannot be asked to know the command language of a printer, and a wrong
guess prints garbage or nothing.

## Decision
1. **One encoder interface.** `LabelEncoder` (`sls_printing/lib/src/encode/`)
   turns `PrintPlan`s into the bytes of one language: EPL2, EPL2 raster, ZPL II,
   TSPL/TSPL2, ESC/POS (`GS v 0` raster, optional cut) and CPCL (bitmap only).
   `encoderFor(language)` returns `null` for `systemDriver`.
2. **Capability-driven planner.** `capabilitiesOf(language)` says what a
   language does natively. EPL2/ZPL: text, bar codes, shapes. TSPL: bar codes
   and shapes, text as bitmap. ESC/POS, CPCL, raster, system driver: the whole
   label is one bitmap (`planModeFor` forces `PlanMode.fullRaster`). The
   planner clips the label to the print-head width (`maxWidthDots`).
3. **System driver mode.** For printers without a supported language the
   label is rendered as a 1-bit image at the printer DPI and handed to the OS:
   Windows GDI (`GdiLabelPrinter`: DEVMODE paper size in 0.1 mm, CreateDC,
   StartDoc, one page per copy) and Android print framework (a PDF whose page
   size is the label size, via the `printing` package). Schema v3 stores the
   language, the verification lock and user label stocks.
4. **Detection, never silent.** `detection.json` maps Windows driver names
   (glob, specific first) and USB vendor ids (linux-usb.org `usb.ids`) to a
   suggested language with a confidence. Unknown printers fall back to the
   system driver at 30 %. Confidence values are the project's judgement, not
   measurements. The user can always override the language.
5. **Add-printer flow** (`/printers/add`): scan → suggestion card with
   confidence and note → preset (model + label stock from `presets.json`,
   datasheet values) → *Test & confirm*: a test label is printed through the
   real path and the user answers "printed correctly?". Only "yes" locks the
   printer as **verified** (pill on the printers page). "Save without testing"
   keeps it unverified.

## Consequences
- Every encoder and both OS paths are covered by byte-level and fake-driver
  tests only. **No encoder, GDI or Android print path has been tried on a
  printer.** The hardware checklist in the Arabic guide must be run per
  language before claiming support.
- Raster-only languages send larger jobs (full label bitmap); speed and
  memory on low-end printers are unknown.
- Android lists only USB devices with a printer-class interface (class 7)
  or the Zebra vendor id `0a5f`; other USB printers are invisible there and
  need the system print service or the network.
- On Windows the system-driver path needs an installed driver. A printer
  reachable only by IP (no driver installed) can use a native language over
  TCP 9100, but not the system driver until the user installs its driver.
- Detection tables are data (`app/assets/printing/`), so new models can be
  added without code changes.
