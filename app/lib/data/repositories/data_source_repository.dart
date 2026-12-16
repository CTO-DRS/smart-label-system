import 'dart:convert';

import 'package:drift/drift.dart';
import 'package:sls_import/sls_import.dart';
import 'package:uuid/uuid.dart';

import '../db/database.dart' hide PrinterProfile;
import 'audit_repository.dart';

/// A stored data set as listed in the UI.
class DataSourceSummary {
  const DataSourceSummary({
    required this.id,
    required this.name,
    required this.type,
    required this.columns,
    required this.rowCount,
    required this.invalidCount,
    required this.mapping,
    this.importedAt,
  });
  final String id, name, type;
  final List<String> columns;
  final int rowCount, invalidCount;
  final ColumnMapping mapping;
  final DateTime? importedAt;
}

/// Persists imported data (`data_sources` + `data_records`) and the column
/// mapping chosen for it. One import is one transaction.
class DataSourceRepository {
  DataSourceRepository(this._db, this._audit, {DateTime Function()? clock})
    : _now = clock ?? DateTime.now;
  final AppDatabase _db;
  final AuditRepository _audit;
  final DateTime Function() _now;

  Future<String> save(String name, ImportResult r) async {
    final id = const Uuid().v4();
    await _db.transaction(() async {
      await _db
          .into(_db.dataSources)
          .insert(
            DataSourcesCompanion.insert(
              id: id,
              name: name,
              type: r.format.name,
              configJson: Value(
                jsonEncode({'columns': r.columns, 'info': r.info, 'warnings': r.warnings}),
              ),
              importedAt: Value(_now()),
            ),
          );
      await _db.batch((b) {
        b.insertAll(_db.dataRecords, [
          for (final row in r.rows)
            DataRecordsCompanion.insert(
              sourceId: id,
              rowNo: row.rowNo,
              payloadJson: jsonEncode(row.values),
              valid: Value(row.valid),
              errorsJson: Value(jsonEncode(row.errors)),
            ),
        ]);
      });
    });
    await _audit.append('data.import', 'data_source', id, {
      'rows': r.rows.length,
      'format': r.format.name,
    });
    return id;
  }

  Stream<List<DataSourceSummary>> watchAll() {
    final count = _db.dataRecords.id.count();
    final bad = _db.dataRecords.id.count(filter: _db.dataRecords.valid.equals(false));
    final q =
        _db.select(_db.dataSources).join([
            leftOuterJoin(_db.dataRecords, _db.dataRecords.sourceId.equalsExp(_db.dataSources.id)),
          ])
          ..addColumns([count, bad])
          ..groupBy([_db.dataSources.id])
          ..orderBy([OrderingTerm.desc(_db.dataSources.importedAt)]);
    return q.watch().map(
      (rows) => [
        for (final r in rows)
          _summary(r.readTable(_db.dataSources), r.read(count) ?? 0, r.read(bad) ?? 0),
      ],
    );
  }

  Future<DataSourceSummary?> get(String id) async {
    final s = await (_db.select(_db.dataSources)..where((t) => t.id.equals(id))).getSingleOrNull();
    if (s == null) return null;
    final rows = await records(id);
    return _summary(s, rows.length, rows.where((r) => !r.valid).length);
  }

  /// All rows in source order.
  Future<List<ImportedRow>> records(String sourceId) async {
    final rows =
        await (_db.select(_db.dataRecords)
              ..where((t) => t.sourceId.equals(sourceId))
              ..orderBy([(t) => OrderingTerm.asc(t.rowNo)]))
            .get();
    return [
      for (final r in rows)
        ImportedRow(
          r.rowNo,
          (jsonDecode(r.payloadJson) as Map).cast<String, Object?>(),
          errors: (jsonDecode(r.errorsJson) as List).cast<String>(),
        ),
    ];
  }

  /// Database ids of the rows, in the same order as [records].
  Future<List<int>> recordIds(String sourceId) async {
    final rows =
        await (_db.select(_db.dataRecords)
              ..where((t) => t.sourceId.equals(sourceId))
              ..orderBy([(t) => OrderingTerm.asc(t.rowNo)]))
            .get();
    return [for (final r in rows) r.id];
  }

  Future<void> saveMapping(String id, ColumnMapping m) =>
      (_db.update(_db.dataSources)..where((t) => t.id.equals(id))).write(
        DataSourcesCompanion(columnMapJson: Value(jsonEncode(m.toJson()))),
      );

  Future<void> delete(String id) async {
    await (_db.delete(_db.dataSources)..where((t) => t.id.equals(id))).go();
    await _audit.append('data.delete', 'data_source', id, const {});
  }

  DataSourceSummary _summary(DataSource s, int n, int bad) {
    final cfg = (jsonDecode(s.configJson) as Map).cast<String, Object?>();
    final map = (jsonDecode(s.columnMapJson) as Map).cast<String, Object?>();
    return DataSourceSummary(
      id: s.id,
      name: s.name,
      type: s.type,
      columns: ((cfg['columns'] as List?) ?? const []).cast<String>(),
      rowCount: n,
      invalidCount: bad,
      mapping: ColumnMapping.fromJson(map),
      importedAt: s.importedAt,
    );
  }
}
