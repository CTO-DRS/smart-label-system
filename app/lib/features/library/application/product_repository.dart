import 'package:drift/drift.dart';
import 'package:sls_import/sls_import.dart';
import 'package:uuid/uuid.dart';

import '../../../data/db/database.dart';
import '../../../data/repositories/audit_repository.dart';

/// The local product library (`products` table, schema v4). Every change
/// is audited. Search matches name, SKU and bar code.
class ProductRepository {
  ProductRepository(this._db, this._audit, {DateTime Function()? clock})
    : _now = clock ?? DateTime.now;
  final AppDatabase _db;
  final AuditRepository _audit;
  final DateTime Function() _now;

  static ProductRecord fromRow(Product r) => ProductRecord(
    id: r.id,
    name: r.nameAr,
    sku: r.sku,
    barcode: r.barcode,
    priceMinor: r.priceMinor,
    currency: r.currency,
    unit: r.unit,
    expiryDays: r.expiryDays,
    notes: r.notes,
    imageAssetId: r.imageAssetId,
    defaultTemplateId: r.defaultTemplateId,
  );

  ProductsCompanion _row(ProductRecord p, String id) => ProductsCompanion.insert(
    id: id,
    sku: p.sku,
    nameAr: p.name.trim(),
    priceMinor: p.priceMinor,
    currency: p.currency,
    unit: Value(p.unit),
    barcode: Value(p.barcode),
    expiryDays: Value(p.expiryDays),
    notes: Value(p.notes),
    imageAssetId: Value(p.imageAssetId),
    defaultTemplateId: Value(p.defaultTemplateId),
    updatedAt: Value(_now()),
  );

  Stream<List<ProductRecord>> watch({String query = ''}) {
    final q = query.trim();
    final s = _db.select(_db.products)..orderBy([(t) => OrderingTerm.asc(t.nameAr)]);
    if (q.isNotEmpty) {
      final like = '%$q%';
      s.where((t) => t.nameAr.like(like) | t.sku.like(like) | t.barcode.like(like));
    }
    return s.watch().map((rows) => rows.map(fromRow).toList());
  }

  Future<List<ProductRecord>> all() => watch().first;

  Future<ProductRecord?> get(String id) async {
    final r = await (_db.select(_db.products)..where((t) => t.id.equals(id))).getSingleOrNull();
    return r == null ? null : fromRow(r);
  }

  Future<ProductRecord?> byBarcode(String code) async {
    final c = latinDigits(code.trim());
    if (c.isEmpty) return null;
    final r =
        await (_db.select(_db.products)
              ..where((t) => t.barcode.equals(c))
              ..limit(1))
            .getSingleOrNull();
    return r == null ? null : fromRow(r);
  }

  /// Inserts (empty id) or updates; returns the id. Throws
  /// [ArgumentError] when [ProductRecord.validate] fails.
  Future<String> save(ProductRecord p) async {
    final errors = p.validate();
    if (errors.isNotEmpty) throw ArgumentError.value(errors, 'product');
    final id = p.id.isEmpty ? const Uuid().v4() : p.id;
    await _db.into(_db.products).insertOnConflictUpdate(_row(p, id));
    await _audit.append(p.id.isEmpty ? 'product.create' : 'product.update', 'product', id);
    return id;
  }

  /// Adds many products in one transaction (import); returns how many.
  Future<int> addAll(List<ProductRecord> ps) async {
    await _db.transaction(() async {
      await _db.batch((b) {
        b.insertAll(_db.products, [for (final p in ps) _row(p, const Uuid().v4())]);
      });
    });
    await _audit.append('product.import', 'product', null, {'rows': ps.length});
    return ps.length;
  }

  /// Links [productId] to a built-in template (null clears it).
  Future<void> setDefaultTemplate(String productId, String? templateId) async {
    await (_db.update(_db.products)..where((t) => t.id.equals(productId))).write(
      ProductsCompanion(defaultTemplateId: Value(templateId), updatedAt: Value(_now())),
    );
    await _audit.append('product.template', 'product', productId, {'template': templateId});
  }

  Future<void> delete(Iterable<String> ids) async {
    final list = ids.toList();
    await (_db.delete(_db.products)..where((t) => t.id.isIn(list))).go();
    await _audit.append('product.delete', 'product', null, {'count': list.length});
  }

  /// Puts deleted products back with their ids (undo).
  Future<void> restore(List<ProductRecord> ps) async {
    await _db.batch((b) {
      b.insertAllOnConflictUpdate(_db.products, [for (final p in ps) _row(p, p.id)]);
    });
    await _audit.append('product.undelete', 'product', null, {'count': ps.length});
  }
}
