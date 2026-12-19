import 'package:meta/meta.dart';

import 'sync_record.dart';

/// What the ledger remembers about a record (no data, only its hash).
@immutable
class LedgerEntry {
  const LedgerEntry({
    required this.kind,
    required this.id,
    required this.version,
    required this.updatedAt,
    required this.deviceId,
    required this.hash,
    this.deleted = false,
  });
  final String kind, id, deviceId, hash;
  final int version;
  final DateTime updatedAt;
  final bool deleted;

  String get key => '$kind/$id';

  static LedgerEntry of(SyncRecord r) => LedgerEntry(
    kind: r.kind,
    id: r.id,
    version: r.version,
    updatedAt: r.updatedAt,
    deviceId: r.deviceId,
    hash: r.hash,
    deleted: r.deleted,
  );

  Map<String, Object?> toJson() => {
    'kind': kind,
    'id': id,
    'v': version,
    'at': updatedAt.toUtc().toIso8601String(),
    'dev': deviceId,
    'h': hash,
    if (deleted) 'del': true,
  };

  static LedgerEntry fromJson(Map<String, Object?> j) => LedgerEntry(
    kind: j['kind']! as String,
    id: j['id']! as String,
    version: (j['v']! as num).toInt(),
    updatedAt: DateTime.parse(j['at']! as String).toUtc(),
    deviceId: j['dev']! as String,
    hash: j['h']! as String,
    deleted: j['del'] == true,
  );
}

/// The device's sync bookkeeping. The app's tables have no sync columns;
/// instead the ledger compares each record's content hash with the last one
/// it saw ([observe]): a new or changed record gets the next version stamped
/// with this device, a record that disappeared becomes a tombstone. Records
/// written by a merge are recorded with the sender's stamp ([accept]), so
/// they do not count as local changes.
class SyncLedger {
  SyncLedger(this.deviceId, [Iterable<LedgerEntry> entries = const []])
    : _entries = {for (final e in entries) e.key: e};

  final String deviceId;
  final Map<String, LedgerEntry> _entries;

  Iterable<LedgerEntry> get entries => _entries.values;
  LedgerEntry? operator [](String key) => _entries[key];

  /// Stamps changes in [current] (`kind/id` → data) and returns every record
  /// with its stamp, tombstones included.
  List<SyncRecord> observe(
    Map<String, ({String kind, String id, Map<String, Object?> data})> current,
    DateTime now,
  ) {
    final out = <SyncRecord>[];
    for (final MapEntry(:key, value: c) in current.entries) {
      final h = dataHash(c.data);
      var e = _entries[key];
      if (e == null || e.deleted || e.hash != h) {
        e = LedgerEntry(
          kind: c.kind,
          id: c.id,
          version: (e?.version ?? 0) + 1,
          updatedAt: now,
          deviceId: deviceId,
          hash: h,
        );
        _entries[key] = e;
      }
      out.add(
        SyncRecord(
          kind: e.kind,
          id: e.id,
          version: e.version,
          updatedAt: e.updatedAt,
          deviceId: e.deviceId,
          data: c.data,
          hash: h,
        ),
      );
    }
    for (final e in _entries.values.toList()) {
      if (current.containsKey(e.key)) continue;
      var t = e;
      if (!e.deleted) {
        t = LedgerEntry(
          kind: e.kind,
          id: e.id,
          version: e.version + 1,
          updatedAt: now,
          deviceId: deviceId,
          hash: dataHash(null),
          deleted: true,
        );
        _entries[e.key] = t;
      }
      out.add(
        SyncRecord(
          kind: t.kind,
          id: t.id,
          version: t.version,
          updatedAt: t.updatedAt,
          deviceId: t.deviceId,
        ),
      );
    }
    return out;
  }

  /// Records a remote winner after the app wrote it.
  void accept(SyncRecord r) => _entries[r.key] = LedgerEntry.of(r);

  /// Drops tombstones older than [before]. A device that has not synced
  /// since then could bring the deleted record back; the app keeps 180 days.
  int purgeTombstones(DateTime before) {
    final old = [
      for (final e in _entries.values)
        if (e.deleted && e.updatedAt.isBefore(before)) e.key,
    ];
    old.forEach(_entries.remove);
    return old.length;
  }

  Map<String, Object?> toJson() => {
    'device': deviceId,
    'entries': [for (final e in _entries.values) e.toJson()],
  };

  static SyncLedger fromJson(Map<String, Object?> j) => SyncLedger(j['device']! as String, [
    for (final e in (j['entries'] as List? ?? const [])) LedgerEntry.fromJson((e as Map).cast()),
  ]);
}
