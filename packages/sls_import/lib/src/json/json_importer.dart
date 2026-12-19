import 'dart:convert';

import '../csv/text_decoding.dart';
import '../import_contracts.dart';

/// JSON → [ImportResult]. Accepts an array of objects, or an object with a
/// `records`/`rows`/`items`/`products`/`data` array. Nested objects are
/// flattened to dotted columns (`price.amount`); arrays and other values are
/// kept as JSON text. Column order follows first appearance.
class JsonImporter implements DataImporter {
  JsonImporter({this.limits = const ImportLimits()});
  final ImportLimits limits;

  static const listKeys = ['records', 'rows', 'items', 'products', 'data'];

  @override
  ImportFormat get format => ImportFormat.json;

  @override
  Future<ImportResult> import(List<int> bytes) async => importSync(bytes);

  ImportResult importSync(List<int> bytes) {
    if (bytes.length > limits.maxBytes) throw ImportException('file.too_large');
    Object? root;
    try {
      root = jsonDecode(decodeText(bytes).text);
    } on FormatException catch (e) {
      throw ImportException('json.invalid', e.message);
    }
    List<Object?>? list;
    if (root is List) list = root;
    if (root is Map) {
      for (final k in listKeys) {
        if (root[k] is List) {
          list = root[k] as List;
          break;
        }
      }
    }
    if (list == null) throw ImportException('json.no_records');
    final columns = <String>[];
    final seen = <String>{};
    final rows = <ImportedRow>[];
    final warnings = <String>[];
    for (var i = 0; i < list.length; i++) {
      if (rows.length >= limits.maxRows) {
        warnings.add('rows.truncated:${limits.maxRows}');
        break;
      }
      final item = list[i];
      if (item is! Map) {
        rows.add(ImportedRow(i + 1, const {}, errors: ['row.not_object']));
        continue;
      }
      final flat = <String, Object?>{};
      _flatten(item.cast<String, Object?>(), '', flat, 0);
      for (final k in flat.keys) {
        if (seen.add(k)) {
          if (columns.length >= limits.maxColumns) throw ImportException('columns.too_many');
          columns.add(k);
        }
      }
      rows.add(ImportedRow(i + 1, flat));
    }
    return ImportResult(
      format: ImportFormat.json,
      columns: columns,
      rows: rows,
      warnings: warnings,
    );
  }

  void _flatten(Map<String, Object?> m, String prefix, Map<String, Object?> out, int depth) {
    for (final e in m.entries) {
      final key = prefix.isEmpty ? e.key : '$prefix.${e.key}';
      final v = e.value;
      if (v is Map && depth < 4) {
        _flatten(v.cast<String, Object?>(), key, out, depth + 1);
      } else if (v is Map || v is List) {
        final j = jsonEncode(v);
        out[key] = j.length > limits.maxCellChars ? j.substring(0, limits.maxCellChars) : j;
      } else if (v is String && v.length > limits.maxCellChars) {
        out[key] = v.substring(0, limits.maxCellChars);
      } else {
        out[key] = v;
      }
    }
  }
}
