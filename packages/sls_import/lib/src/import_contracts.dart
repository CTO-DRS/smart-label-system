import 'package:meta/meta.dart';

/// Supported source formats.
enum ImportFormat { csv, xlsx, xls, json }

@immutable
class ImportedRow {
  ImportedRow(this.rowNo, Map<String, Object?> values, {List<String> errors = const []})
    : values = Map.unmodifiable(values),
      errors = List.unmodifiable(errors);

  /// 1-based row number in the source (header excluded for CSV/XLSX data
  /// rows, so the first data row of a file with a header is row 2).
  final int rowNo;
  final Map<String, Object?> values;
  final List<String> errors;
  bool get valid => errors.isEmpty;
}

@immutable
class ImportResult {
  ImportResult({
    required this.format,
    required List<String> columns,
    required List<ImportedRow> rows,
    List<String> warnings = const [],
    Map<String, String> info = const {},
  }) : columns = List.unmodifiable(columns),
       rows = List.unmodifiable(rows),
       warnings = List.unmodifiable(warnings),
       info = Map.unmodifiable(info);

  final ImportFormat format;
  final List<String> columns;
  final List<ImportedRow> rows;

  /// File-level notes (`rows.truncated`, `header.duplicate:<name>`, …).
  final List<String> warnings;

  /// Detected facts: `encoding`, `delimiter`, `sheet`.
  final Map<String, String> info;

  int get validCount => rows.where((r) => r.valid).length;
}

/// Thrown when a file cannot be read at all (not a CSV/XLSX/JSON, zip bomb,
/// too large, no sheet …). Row-level problems go into [ImportedRow.errors].
class ImportException implements Exception {
  ImportException(this.code, [this.detail]);
  final String code;
  final String? detail;
  @override
  String toString() => 'ImportException($code${detail == null ? '' : ': $detail'})';
}

/// Limits that keep a hostile or accidental huge file from exhausting memory.
@immutable
class ImportLimits {
  const ImportLimits({
    this.maxBytes = 50 * 1024 * 1024,
    this.maxRows = 100000,
    this.maxColumns = 200,
    this.maxCellChars = 4000,
  });
  final int maxBytes;
  final int maxRows;
  final int maxColumns;
  final int maxCellChars;
}

abstract interface class DataImporter {
  ImportFormat get format;
  Future<ImportResult> import(List<int> bytes);
}

/// Unique, non-empty column names: blanks become `column_N` (1-based) and
/// repeats get ` (2)`, ` (3)` … Warnings are added for each change.
List<String> normalizeHeaders(List<String> raw, List<String> warnings) {
  final seen = <String, int>{};
  final out = <String>[];
  for (var i = 0; i < raw.length; i++) {
    var h = raw[i].replaceAll(RegExp(r'\s+'), ' ').trim();
    if (h.isEmpty) {
      h = 'column_${i + 1}';
      warnings.add('header.empty:${i + 1}');
    }
    final n = (seen[h] ?? 0) + 1;
    seen[h] = n;
    if (n > 1) {
      warnings.add('header.duplicate:$h');
      h = '$h ($n)';
    }
    out.add(h);
  }
  return out;
}
