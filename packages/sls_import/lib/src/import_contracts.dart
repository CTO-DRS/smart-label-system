import 'package:meta/meta.dart';

/// Phase 1 STUB: contracts only. CSV/XLSX/JSON importers and the column
/// mapper are Phase 3 work and are NOT implemented.
enum ImportFormat { csv, xlsx, json }

@immutable
class ImportedRow {
  ImportedRow(this.rowNo, Map<String, Object?> values, {List<String> errors = const []})
    : values = Map.unmodifiable(values),
      errors = List.unmodifiable(errors);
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
  }) : columns = List.unmodifiable(columns),
       rows = List.unmodifiable(rows);
  final ImportFormat format;
  final List<String> columns;
  final List<ImportedRow> rows;
  int get validCount => rows.where((r) => r.valid).length;
}

/// Implemented in Phase 3.
abstract interface class DataImporter {
  ImportFormat get format;
  Future<ImportResult> import(List<int> bytes);
}
