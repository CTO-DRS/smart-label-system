import '../import_contracts.dart';
import 'csv_parser.dart';
import 'text_decoding.dart';

/// CSV → [ImportResult]. Encoding and delimiter are detected unless given.
/// The first row is the header when [hasHeader] (default); otherwise
/// columns are named `column_1` …
class CsvImporter implements DataImporter {
  CsvImporter({this.delimiter, this.hasHeader = true, this.limits = const ImportLimits()});

  final String? delimiter;
  final bool hasHeader;
  final ImportLimits limits;

  @override
  ImportFormat get format => ImportFormat.csv;

  @override
  Future<ImportResult> import(List<int> bytes) async => importSync(bytes);

  ImportResult importSync(List<int> bytes) {
    if (bytes.length > limits.maxBytes) throw ImportException('file.too_large', '${bytes.length}');
    final decoded = decodeText(bytes);
    return importText(decoded.text, encoding: decoded.encoding.name);
  }

  ImportResult importText(String text, {String encoding = 'text'}) {
    if (text.startsWith('\uFEFF')) text = text.substring(1);
    final d = delimiter ?? CsvParser.detectDelimiter(text);
    final warnings = <String>[];
    final all = CsvParser.parse(text, delimiter: d, maxRows: limits.maxRows + (hasHeader ? 1 : 0));
    if (all.isEmpty) throw ImportException('file.empty');
    final width = hasHeader ? all.first.length : all.fold(0, (m, r) => r.length > m ? r.length : m);
    if (width > limits.maxColumns) throw ImportException('columns.too_many', '$width');
    final headerRow = hasHeader ? all.first : const <String>[];
    final columns = normalizeHeaders([
      for (var i = 0; i < width; i++) i < headerRow.length ? headerRow[i] : '',
    ], hasHeader ? warnings : <String>[]);
    final body = hasHeader ? all.skip(1) : all;
    final rows = <ImportedRow>[];
    var rowNo = hasHeader ? 1 : 0;
    for (final r in body) {
      rowNo++;
      final errors = <String>[];
      // Short rows are padded (trailing empty cells are common); extra
      // cells mean a shifted row and are an error.
      if (r.skip(columns.length).any((c) => c.trim().isNotEmpty)) {
        errors.add('row.columns:${r.length}/${columns.length}');
      }
      final values = <String, Object?>{};
      for (var i = 0; i < columns.length; i++) {
        var v = i < r.length ? r[i] : '';
        if (v.length > limits.maxCellChars) {
          errors.add('cell.too_long:${columns[i]}');
          v = v.substring(0, limits.maxCellChars);
        }
        values[columns[i]] = v;
      }
      rows.add(ImportedRow(rowNo, values, errors: errors));
    }
    if (rows.length >= limits.maxRows) warnings.add('rows.truncated:${limits.maxRows}');
    return ImportResult(
      format: ImportFormat.csv,
      columns: columns,
      rows: rows,
      warnings: warnings,
      info: {'encoding': encoding, 'delimiter': d == '\t' ? 'tab' : d},
    );
  }
}
