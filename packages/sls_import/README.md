# sls_import

Pure-Dart data import for Smart Label System (Phase 3).

- **CSV** — RFC 4180 parser, delimiter detection (`,` `;` tab `|`), UTF-8 with/without BOM,
  UTF-16 with BOM, Windows-1256 (Arabic Excel exports) fallback.
- **XLSX** — minimal reader on `archive` + `xml`: shared/inline/rich strings, numbers,
  booleans, dates from cell styles (1900 and 1904 systems). Values only, no formulas evaluated.
- **JSON** — array of objects (or `records`/`rows`/`items`/`products`/`data`), nested objects flattened.
- **Column mapping** — `ColumnMapper.suggest` matches template fields to headers by name,
  normalized Arabic forms and an Arabic/English synonym table.

Limits (`ImportLimits`): 50 MB, 100 000 rows, 200 columns, 4 000 characters per cell.
