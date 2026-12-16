# ADR 0008 — Phase 3: variable data, import, batch printing, offline assistant

**Status:** accepted (software only; batch printing not verified on hardware).

## Decision
- **Variable data lives in `sls_layout`.** Text and bar code content may hold
  `{{field|step|step}}` placeholders (`TemplateText`). Steps plug into the
  existing `FormatPipeline`: `pad`, `padright`, `serial:START[:STEP]` (BigInt
  exact), `add`, `checkdigit` (GS1 mod-10), `date:PATTERN[:ar|en]`, plus the
  Phase 1 formatters. System fields (`$seq`, `$date`, …) come from a
  `MergeContext`. Hijri dates use Umm al-Qura via the pure-Dart `hijri`
  package (1356–1500 AH); outside that range is an error, not a guess.
  An unclosed `{{` or an unknown step is a parse error so a typo never prints
  silently; a missing field renders empty (or `default:`) and is reported.
- **Import is a pure-Dart package (`sls_import`).** CSV (UTF-8 ± BOM, UTF-16
  with BOM, Windows-1256 fallback; delimiter detection), XLSX (own minimal
  OOXML reader: shared/inline strings, numbers, booleans, style-detected dates,
  cached formula values; no `.xls`, no macros) and JSON (array of objects).
  `ImportLimits` (50 MB, 100 000 rows, 200 columns, 4 000 chars/cell) and a
  per-part size check inside the XLSX zip bound memory. Column mapping uses an Arabic/English synonym
  table and the Arabic normalizer.
- **Batch planning is in `sls_printing` (`BatchPlanner`).** "N records ×
  copies" (fixed or from a per-record field, optional record range, cap of
  10 000 physical labels). Each merged label is checked with the Phase 2
  `PrintPlanner` (native/bitmap decision, image buffer vs printer memory);
  problems are listed per record (ok / invalid / blocked / skipped) before
  anything is sent. When the template does not vary per copy (no `$copy`, `$seq`
  or `$now`), a record is merged and checked once and carries its copy count.
- **The assistant is offline and rule-based (`sls_assistant`).**
  An Arabic/English intent parser (size, count, fields, bar code/QR, dates,
  copies), a design generator that turns the plan into a `LabelDocument`, and
  a design advisor with 20+ checks (text overflow / too small / Arabic font /
  RTL, bar code & QR density and quiet zone, element outside / near edge,
  overlap, contrast, label memory). Every finding carries a stable code and,
  where safe, a one-tap fix. An `AssistantProvider` interface allows a cloud
  model later; none is bundled, no key is read, and cloud use stays off unless
  enabled *and* consented.

## Consequences
- No network is needed for any Phase 3 feature.
- The advisor is heuristic: it measures with the same font metrics as the
  renderer but cannot judge real print quality — hardware checks still decide.
- Large batches are planned in memory; 10 000 labels is the hard cap.
