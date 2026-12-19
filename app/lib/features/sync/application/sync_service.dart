import 'dart:convert';
import 'dart:math';

import 'package:flutter/foundation.dart';
import 'package:sls_core/sls_core.dart';
import 'package:sls_team/sls_team.dart';

import '../../../data/db/database.dart';
import '../../../data/repositories/audit_repository.dart';
import '../../../data/repositories/design_repository.dart';
import '../../../data/repositories/settings_repository.dart';

/// What one sync did, for the screen and the audit log.
@immutable
class SyncOutcome {
  const SyncOutcome({
    required this.applied,
    required this.conflicts,
    required this.send,
    this.failed = 0,
  });
  final int applied, conflicts, failed;

  /// Records the other side lacks (LAN: the answer to the phone).
  final List<SyncRecord> send;
}

/// Library, designs and allowed settings ↔ sync records (ADR 0018). The
/// tables have no sync columns: the [SyncLedger] (saved in settings under
/// `sync.ledger`, which never syncs) stamps changes by content hash.
/// Never synced: users and PIN hashes (`team.`), LAN pairing and secrets
/// (`lan.`, key store), printers, data sources, print history, the audit log
/// and product pictures.
class SyncService {
  SyncService(this._db, this._audit, {DateTime Function()? clock, Random? random})
    : _now = clock ?? DateTime.now,
      _random = random ?? Random.secure(),
      _settings = SettingsRepository(_db),
      _designs = DesignRepository(_db, _audit, clock: clock);

  final AppDatabase _db;
  final AuditRepository _audit;
  final SettingsRepository _settings;
  final DesignRepository _designs;
  final DateTime Function() _now;
  final Random _random;

  static const ledgerKey = 'sync.ledger', deviceKey = 'sync.device_id';
  static const nameKey = 'sync.device_name', folderKey = 'sync.folder';
  static const filter = SyncFilter(
    settingPrefixes: ['ui.theme_mode', 'ui.units', 'editor.grid_visible', 'editor.snap_enabled'],
  );
  static const keepTombstones = Duration(days: 180);
  static const _codec = DocumentCodec();

  Future<String> deviceId() async {
    final v = await _settings.readString(deviceKey);
    if (v != null) return v;
    final id = List.generate(
      8,
      (_) => _random.nextInt(256).toRadixString(16).padLeft(2, '0'),
    ).join();
    await _settings.write(deviceKey, id);
    return id;
  }

  Future<SyncLedger> _ledger() async {
    final j = await _settings.read(ledgerKey);
    return j is Map ? SyncLedger.fromJson(j.cast()) : SyncLedger(await deviceId());
  }

  Future<void> _saveLedger(SyncLedger l) async {
    l.purgeTombstones(_now().toUtc().subtract(keepTombstones));
    await _settings.write(ledgerKey, l.toJson());
  }

  Future<Map<String, ({String kind, String id, Map<String, Object?> data})>> _current() async {
    final out = <String, ({String kind, String id, Map<String, Object?> data})>{};
    void put(String kind, String id, Map<String, Object?> data) =>
        out['$kind/$id'] = (kind: kind, id: id, data: data);
    final designs = await (_db.select(_db.designs)..where((d) => d.deletedAt.isNull())).get();
    for (final d in designs) {
      put('design', d.id, {'kind': d.kind, 'name': d.name, 'doc': d.documentJson});
    }
    for (final p in await _db.select(_db.products).get()) {
      put(
        'product',
        p.id,
        p.toJson()
          ..remove('id')
          ..remove('imageAssetId'),
      );
    }
    for (final b in await _db.select(_db.productBatches).get()) {
      put('batch', b.id, b.toJson()..remove('id'));
    }
    for (final s in await _db.select(_db.settings).get()) {
      if (filter.settingAllowed(s.key)) put('setting', s.key, {'v': s.valueJson});
    }
    return out;
  }

  /// Every record of this device, stamped.
  Future<List<SyncRecord>> snapshot() async {
    final l = await _ledger();
    final recs = l.observe(await _current(), _now().toUtc());
    await _saveLedger(l);
    return recs;
  }

  /// Merges [remote] into this device (last writer wins per record).
  Future<SyncOutcome> merge(List<SyncRecord> remote, {required String from}) async {
    final mine = await snapshot();
    final allowed = [
      for (final r in remote)
        if (filter.allows(r.kind, r.id)) r,
    ];
    final m = mergeRecords(mine, allowed);
    final l = await _ledger();
    var failed = 0;
    const order = ['product', 'batch', 'design', 'setting'];
    final apply = [...m.apply]
      ..sort((a, b) {
        // Writes parents first; deletes children first.
        final ia = order.indexOf(a.kind), ib = order.indexOf(b.kind);
        if (a.deleted != b.deleted) return a.deleted ? 1 : -1;
        return a.deleted ? ib.compareTo(ia) : ia.compareTo(ib);
      });
    for (final r in apply) {
      try {
        await _apply(r);
        l.accept(r);
      } on Object {
        failed++; // not accepted: tried again on the next sync
      }
    }
    await _saveLedger(l);
    await _audit.append('sync.apply', 'sync', null, {
      'from': from,
      'applied': apply.length - failed,
      'conflicts': m.conflicts.length,
      'failed': failed,
    });
    return SyncOutcome(
      applied: apply.length - failed,
      conflicts: m.conflicts.length,
      send: m.send,
      failed: failed,
    );
  }

  Future<void> _apply(SyncRecord r) async {
    final d = r.data;
    switch (r.kind) {
      case 'design':
        final row = await (_db.select(
          _db.designs,
        )..where((x) => x.id.equals(r.id))).getSingleOrNull();
        if (d == null) {
          if (row != null && row.deletedAt == null) await _designs.softDelete(r.id);
          return;
        }
        final doc = _codec.decode(d['doc']! as String);
        if (doc.id != r.id) throw const FormatException('design id');
        if (row == null) {
          await _designs.create(doc, kind: d['kind'] == 'template' ? 'template' : 'design');
        } else {
          if (row.deletedAt != null) await _designs.undelete(r.id);
          await _designs.save(doc, reason: RevisionReason.manual);
        }
      case 'product':
        if (d == null) {
          await (_db.delete(_db.products)..where((x) => x.id.equals(r.id))).go();
          return;
        }
        final old = await (_db.select(
          _db.products,
        )..where((x) => x.id.equals(r.id))).getSingleOrNull();
        await _db
            .into(_db.products)
            .insertOnConflictUpdate(
              Product.fromJson({...d, 'id': r.id, 'imageAssetId': old?.imageAssetId}),
            );
      case 'batch':
        if (d == null) {
          await (_db.delete(_db.productBatches)..where((x) => x.id.equals(r.id))).go();
          return;
        }
        await _db
            .into(_db.productBatches)
            .insertOnConflictUpdate(ProductBatche.fromJson({...d, 'id': r.id}));
      case 'setting':
        if (d == null) {
          await (_db.delete(_db.settings)..where((x) => x.key.equals(r.id))).go();
          return;
        }
        final v = d['v'];
        if (v is! String) throw const FormatException('setting');
        jsonDecode(v); // must be JSON
        await _db
            .into(_db.settings)
            .insertOnConflictUpdate(SettingsCompanion.insert(key: r.id, valueJson: v));
    }
  }

  /// This device's bundle for a shared folder or USB stick.
  Future<SyncBundle> bundle() async => SyncBundle(
    deviceId: await deviceId(),
    deviceName: await _settings.readString(nameKey) ?? 'جهاز',
    createdAt: _now(),
    records: await snapshot(),
  );

  /// Merges a bundle file; refuses this device's own file.
  Future<SyncOutcome> importBundle(List<int> bytes) async {
    final b = SyncBundle.decode(bytes, filter);
    if (b.deviceId == await deviceId()) throw const SyncBundleException('own_bundle');
    return merge(b.records, from: 'bundle:${b.deviceName}');
  }
}
