import 'dart:convert';
import 'dart:typed_data';

import 'package:archive/archive.dart';
import 'package:drift/drift.dart';
import 'package:sls_core/sls_core.dart';

import '../db/database.dart';
import '../repositories/audit_repository.dart';
import '../repositories/design_repository.dart';

const String backupFormatV1 = 'sls.backup/v1';

class BackupException implements Exception {
  BackupException(this.reason);
  final String reason;
  @override
  String toString() => 'BackupException: $reason';
}

class BackupSummary {
  BackupSummary(this.createdAt, this.rowCounts);
  final DateTime createdAt;
  final Map<String, int> rowCounts;
  int get designs => rowCounts['designs'] ?? 0;
}

/// Full local backup as a `.slbackup` ZIP:
///
/// ```text
/// manifest.json          format, db schema version, per-table sha256 + rows
/// tables/<table>.json    all rows of the table (blobs base64-encoded)
/// ```
///
/// Restore verifies every checksum, the schema version, column names and
/// every stored design document *before* touching the database, then
/// replaces the data in one transaction (all-or-nothing). The audit log is
/// exported for reference but never overwritten (it is append-only).
class BackupService {
  BackupService(this._db, this._audit, {DateTime Function()? clock}) : _now = clock ?? DateTime.now;

  final AppDatabase _db;
  final AuditRepository _audit;
  final DateTime Function() _now;

  /// Restorable tables in foreign-key-safe insertion order.
  static const List<String> restorable = [
    'template_categories',
    'designs',
    'design_revisions',
    'assets',
    'printers',
    'printer_profiles',
    'data_sources',
    'data_records',
    'products',
    'print_jobs',
    'print_job_items',
    'consents',
    'integration_links',
    'settings',
  ];
  static const List<String> exportOnly = ['audit_log'];
  static const int maxBytes = 512 * 1024 * 1024;

  Map<String, Set<String>> get _columns => {
    for (final t in _db.allTables) t.actualTableName: {for (final c in t.$columns) c.name},
  };

  Future<Uint8List> export() async {
    final archive = Archive();
    final tables = <String, Object?>{};
    for (final t in [...restorable, ...exportOnly]) {
      final rows = await _db.customSelect('SELECT * FROM "$t"').get();
      final data = utf8.encode(jsonEncode([for (final r in rows) _encodeRow(r.data)]));
      archive.add(ArchiveFile.bytes('tables/$t.json', data));
      tables[t] = {'rows': rows.length, 'sha256': sha256Hex(data), 'size': data.length};
    }
    final manifest = {
      'format': backupFormatV1,
      'createdAt': _now().toUtc().toIso8601String(),
      'schemaVersion': _db.schemaVersion,
      'tables': tables,
    };
    archive.add(ArchiveFile.string('manifest.json', jsonEncode(manifest)));
    await _audit.append('backup.export', 'database', null, {'tables': tables.length});
    return ZipEncoder().encodeBytes(archive);
  }

  /// Validates a backup without changing anything.
  BackupSummary inspect(List<int> bytes) => _parse(bytes).$1;

  Future<BackupSummary> restore(List<int> bytes) async {
    final (summary, data) = _parse(bytes);
    final cols = _columns;
    await _db.transaction(() async {
      for (final t in restorable.reversed) {
        await _db.customStatement('DELETE FROM "$t"');
      }
      for (final t in restorable) {
        for (final row in data[t]!) {
          final keys = row.keys.toList();
          if (!cols[t]!.containsAll(keys)) throw BackupException('unknown column in $t');
          final names = keys.map((k) => '"$k"').join(', ');
          final marks = List.filled(keys.length, '?').join(', ');
          await _db.customStatement('INSERT INTO "$t" ($names) VALUES ($marks)', [
            for (final k in keys) row[k],
          ]);
        }
      }
    });
    await _audit.append('backup.restore', 'database', null, summary.rowCounts);
    return summary;
  }

  (BackupSummary, Map<String, List<Map<String, Object?>>>) _parse(List<int> bytes) {
    if (bytes.length > maxBytes) throw BackupException('file too large');
    final Archive a;
    try {
      a = ZipDecoder().decodeBytes(bytes, verify: true);
    } catch (_) {
      throw BackupException('not a valid backup file');
    }
    Uint8List file(String name) {
      final f = a.findFile(name);
      if (f == null) throw BackupException('missing $name');
      return f.readBytes() ?? Uint8List(0);
    }

    try {
      final m = JsonReader.of(jsonDecode(utf8.decode(file('manifest.json'))), 'manifest');
      if (m.str('format') != backupFormatV1) throw BackupException('unsupported format');
      final version = m.integer('schemaVersion');
      if (version > _db.schemaVersion) throw BackupException('backup is from a newer app version');
      if (version < 1) throw BackupException('bad schema version');
      final tables = m.object('tables');
      final cols = _columns;
      final out = <String, List<Map<String, Object?>>>{};
      final counts = <String, int>{};
      for (final t in restorable) {
        final info = tables.object(t);
        final raw = file('tables/$t.json');
        if (raw.length != info.integer('size') || sha256Hex(raw) != info.str('sha256')) {
          throw BackupException('checksum mismatch in $t');
        }
        final rows = [
          for (final (i, r) in (jsonDecode(utf8.decode(raw)) as List).indexed)
            _decodeRow(JsonReader.of(r, '$t[$i]').map),
        ];
        if (rows.length != info.integer('rows')) throw BackupException('row count mismatch in $t');
        for (final r in rows) {
          if (!cols[t]!.containsAll(r.keys)) throw BackupException('unknown column in $t');
        }
        out[t] = rows;
        counts[t] = rows.length;
      }
      _verifyDesigns(out['designs']!);
      return (BackupSummary(DateTime.parse(m.str('createdAt')), counts), out);
    } on BackupException {
      rethrow;
    } on FormatException catch (e) {
      throw BackupException('malformed backup: ${e.message}');
    } on TypeError {
      throw BackupException('malformed backup');
    }
  }

  static void _verifyDesigns(List<Map<String, Object?>> rows) {
    const codec = DocumentCodec();
    for (final r in rows) {
      final json = r['document_json'];
      if (json is! String || documentChecksum(json) != r['checksum_sha256']) {
        throw BackupException('design ${r['id']} checksum mismatch');
      }
      codec.decode(json); // throws FormatException when invalid
    }
  }

  static Map<String, Object?> _encodeRow(Map<String, Object?> row) => {
    for (final e in row.entries)
      e.key: e.value is Uint8List ? {r'$b64': base64Encode(e.value! as Uint8List)} : e.value,
  };

  static Map<String, Object?> _decodeRow(Map<String, Object?> row) => {
    for (final e in row.entries)
      e.key: switch (e.value) {
        {r'$b64': final String b} => base64Decode(b),
        final Map<Object?, Object?> _ => throw const FormatException('nested object'),
        final List<Object?> _ => throw const FormatException('nested array'),
        final v => v,
      },
  };
}
