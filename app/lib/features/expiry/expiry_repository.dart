import 'package:drift/drift.dart';
import 'package:sls_assistant/sls_assistant.dart';
import 'package:uuid/uuid.dart';

import '../../data/db/database.dart';
import '../../data/repositories/audit_repository.dart';
import '../../data/repositories/settings_repository.dart';

/// Product batches with expiry dates (`product_batches`, schema v5) and the
/// expiry settings: lead time in days and the notices already shown.
class ExpiryRepository {
  ExpiryRepository(this._db, this._audit, this._settings);
  final AppDatabase _db;
  final AuditRepository _audit;
  final SettingsRepository _settings;

  static const leadKey = 'expiry.leadDays';
  static const sentKey = 'expiry.notified';
  static const defaultLead = 7;

  /// Every batch with its product's name and bar code, live.
  Stream<List<ExpiryBatch>> watch() {
    final q = _db.select(_db.productBatches).join([
      innerJoin(_db.products, _db.products.id.equalsExp(_db.productBatches.productId)),
    ])..orderBy([OrderingTerm.asc(_db.productBatches.expiry)]);
    return q.watch().map(
      (rows) => [
        for (final r in rows)
          () {
            final b = r.readTable(_db.productBatches), p = r.readTable(_db.products);
            return ExpiryBatch(
              id: b.id,
              productId: p.id,
              productName: p.nameAr,
              expiry: b.expiry,
              batch: b.batchNo,
              quantity: b.quantity,
              gtin: p.barcode,
            );
          }(),
      ],
    );
  }

  Future<List<ExpiryBatch>> all() => watch().first;

  /// Adds a batch; [expiry] is stored as that day's local midnight.
  Future<String> add({
    required String productId,
    required DateTime expiry,
    String? batchNo,
    int? quantity,
  }) async {
    final id = const Uuid().v4();
    await _db
        .into(_db.productBatches)
        .insert(
          ProductBatchesCompanion.insert(
            id: id,
            productId: productId,
            batchNo: Value(batchNo == null || batchNo.trim().isEmpty ? null : batchNo.trim()),
            expiry: DateTime(expiry.year, expiry.month, expiry.day),
            quantity: Value(quantity),
            createdAt: DateTime.now(),
          ),
        );
    await _audit.append('batch.create', 'batch', id, {'product': productId});
    return id;
  }

  Future<void> delete(String id) async {
    await (_db.delete(_db.productBatches)..where((t) => t.id.equals(id))).go();
    await _audit.append('batch.delete', 'batch', id);
  }

  /// The newest batch of [productId] (for GS1 (17)/(10) prefill), or null.
  Future<ExpiryBatch?> latestFor(String productId) async {
    final list = (await all()).where((b) => b.productId == productId).toList();
    return list.isEmpty ? null : list.last;
  }

  Future<int> leadDays() async {
    final v = await _settings.read(leadKey);
    return v is int && v >= 0 && v <= 365 ? v : defaultLead;
  }

  Future<void> setLeadDays(int days) => _settings.write(leadKey, days.clamp(0, 365));

  Future<Set<String>> sentKeys() async {
    final v = await _settings.read(sentKey);
    return v is List ? {...v.whereType<String>()} : {};
  }

  /// Remembers notices shown; keys of deleted batches are dropped.
  Future<void> markSent(Iterable<String> keys, Iterable<ExpiryBatch> live) async {
    final ids = {for (final b in live) b.id};
    final keep = {...await sentKeys(), ...keys}.where((k) => ids.contains(k.split(':').first));
    await _settings.write(sentKey, keep.toList());
  }
}
