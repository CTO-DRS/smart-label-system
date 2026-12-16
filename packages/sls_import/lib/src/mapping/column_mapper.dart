import 'package:meta/meta.dart';

import '../import_contracts.dart';
import 'synonyms.dart';

/// How template fields get their values from a data source: each field is
/// read from a column, or set to a constant, or left unmapped.
@immutable
class ColumnMapping {
  ColumnMapping({Map<String, String> columns = const {}, Map<String, String> constants = const {}})
    : columns = Map.unmodifiable(columns),
      constants = Map.unmodifiable(constants);

  /// template field → source column.
  final Map<String, String> columns;

  /// template field → fixed value (applies to every record).
  final Map<String, String> constants;

  ColumnMapping withColumn(String field, String? column) => ColumnMapping(
    columns: {
      for (final e in columns.entries)
        if (e.key != field) e.key: e.value,
      field: ?column,
    },
    constants: {...constants}..remove(field),
  );

  ColumnMapping withConstant(String field, String value) =>
      ColumnMapping(columns: {...columns}..remove(field), constants: {...constants, field: value});

  bool covers(String field) => columns.containsKey(field) || constants.containsKey(field);

  /// Builds the merge record for one row. Columns not mentioned in the
  /// mapping are passed through under their own name too, so templates that
  /// already use the column names work without any mapping.
  Map<String, Object?> recordFor(ImportedRow row) => {
    ...row.values,
    for (final e in columns.entries) e.key: row.values[e.value],
    ...constants,
  };

  Map<String, Object?> toJson() => {'columns': columns, 'constants': constants};

  static ColumnMapping fromJson(Map<String, Object?> json) => ColumnMapping(
    columns: (json['columns'] as Map? ?? const {}).cast<String, String>(),
    constants: (json['constants'] as Map? ?? const {}).cast<String, String>(),
  );

  @override
  bool operator ==(Object other) =>
      other is ColumnMapping && _eq(other.columns, columns) && _eq(other.constants, constants);

  @override
  int get hashCode => Object.hash(
    Object.hashAllUnordered(columns.entries.map((e) => '${e.key}=${e.value}')),
    constants.length,
  );
}

bool _eq(Map<String, String> a, Map<String, String> b) =>
    a.length == b.length && a.entries.every((e) => b[e.key] == e.value);

/// Suggests a mapping from template fields to source columns.
abstract final class ColumnMapper {
  /// For each field: exact column name, then the same after normalizing
  /// (case, Arabic letter forms, spaces/underscores), then a shared synonym
  /// group (`السعر` ↔ `price`). A column is used once.
  static ColumnMapping suggest(Iterable<String> fields, List<String> columns) {
    final used = <String>{};
    final out = <String, String>{};
    final norm = {for (final c in columns) c: normalizeKey(c)};
    String? pick(bool Function(String col) test) {
      for (final c in columns) {
        if (!used.contains(c) && test(c)) return c;
      }
      return null;
    }

    final sorted = fields.toList()..sort();
    for (final pass in [0, 1, 2]) {
      for (final f in sorted) {
        if (out.containsKey(f)) continue;
        final nf = normalizeKey(f);
        final group = synonymGroupOf(f);
        final c = switch (pass) {
          0 => pick((c) => c == f),
          1 => pick((c) => norm[c] == nf),
          _ => group == null ? null : pick((c) => synonymGroupOf(c) == group),
        };
        if (c != null) {
          out[f] = c;
          used.add(c);
        }
      }
    }
    return ColumnMapping(columns: out);
  }

  /// Fields neither mapped nor present as a column of the same name.
  static List<String> unmapped(Iterable<String> fields, ColumnMapping m, List<String> columns) => [
    for (final f in fields)
      if (!m.covers(f) && !columns.contains(f)) f,
  ];
}
