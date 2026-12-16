import '../import_contracts.dart';
import 'xlsx_reader.dart';

/// XLSX → [ImportResult] from one sheet (default: the first). The first
/// non-empty row is the header when [hasHeader].
class XlsxImporter implements DataImporter {
  XlsxImporter({this.sheet, this.hasHeader = true, this.limits = const ImportLimits()});

  final String? sheet;
  final bool hasHeader;
  final ImportLimits limits;

  @override
  ImportFormat get format => ImportFormat.xlsx;

  @override
  Future<ImportResult> import(List<int> bytes) async => importSync(bytes);

  static List<String> sheetNamesOf(List<int> bytes) => XlsxReader(bytes).sheetNames;

  ImportResult importSync(List<int> bytes) {
    final s = XlsxReader(bytes, limits: limits).sheet(sheet);
    final warnings = <String>[];
    bool blank(List<String> r) => r.every((c) => c.trim().isEmpty);
    var start = 0;
    while (start < s.rows.length && blank(s.rows[start])) {
      start++;
    }
    if (start >= s.rows.length) throw ImportException('file.empty');
    final width = hasHeader
        ? s.rows[start].length
        : s.rows.fold(0, (m, r) => r.length > m ? r.length : m);
    final header = hasHeader ? s.rows[start] : const <String>[];
    final columns = normalizeHeaders([
      for (var i = 0; i < width; i++) i < header.length ? header[i] : '',
    ], hasHeader ? warnings : <String>[]);
    final rows = <ImportedRow>[];
    for (var i = hasHeader ? start + 1 : start; i < s.rows.length; i++) {
      final r = s.rows[i];
      if (blank(r)) continue;
      if (rows.length >= limits.maxRows) {
        warnings.add('rows.truncated:${limits.maxRows}');
        break;
      }
      final errors = <String>[
        if (r.skip(columns.length).any((c) => c.trim().isNotEmpty))
          'row.columns:${r.length}/${columns.length}',
      ];
      rows.add(
        ImportedRow(i + 1, {
          for (var c = 0; c < columns.length; c++) columns[c]: c < r.length ? r[c] : '',
        }, errors: errors),
      );
    }
    return ImportResult(
      format: ImportFormat.xlsx,
      columns: columns,
      rows: rows,
      warnings: warnings,
      info: {'sheet': s.name},
    );
  }
}
