import 'package:drift/drift.dart';
import 'package:sls_core/sls_core.dart';

import '../db/database.dart';

/// Content-addressed image store (id = SHA-256 of bytes).
class AssetRepository {
  AssetRepository(this._db);
  final AppDatabase _db;

  Future<String> put(LabelAsset asset) async {
    if (!SlabelPackage.allowedMime.contains(asset.mime)) {
      throw ArgumentError.value(asset.mime, 'mime', 'not an allowed image type');
    }
    await _db
        .into(_db.assets)
        .insert(
          AssetsCompanion.insert(
            id: asset.id,
            sha256: asset.id,
            mime: asset.mime,
            bytes: Value(asset.bytes),
          ),
          mode: InsertMode.insertOrIgnore,
        );
    return asset.id;
  }

  Future<LabelAsset?> get(String id) async {
    final row = await (_db.select(_db.assets)..where((a) => a.id.equals(id))).getSingleOrNull();
    final bytes = row?.bytes;
    if (row == null || bytes == null) return null;
    final asset = LabelAsset(bytes: bytes, mime: row.mime);
    if (asset.id != id) throw FormatException('asset $id is corrupt');
    return asset;
  }

  Future<List<LabelAsset>> getAll(Iterable<String> ids) async => [
    for (final id in ids) ?await get(id),
  ];
}
