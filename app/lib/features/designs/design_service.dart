import 'dart:io';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:sls_core/sls_core.dart';
import 'package:sls_layout/sls_layout.dart';
import 'package:uuid/uuid.dart';

import '../../app/providers.dart';
import '../../data/backup/file_store.dart';
import '../../data/repositories/asset_repository.dart';
import '../../data/repositories/design_repository.dart';

/// Use cases around whole designs (create, import, export, delete), shared
/// by the home, templates and editor features so none of them duplicates
/// this logic.
class DesignService {
  DesignService(this._designs, this._assets, this._files, {Uuid? uuid})
    : _uuid = uuid ?? const Uuid();

  final DesignRepository _designs;
  final AssetRepository _assets;
  final FileStore? _files;
  final Uuid _uuid;
  static const _pkg = SlabelPackage();

  /// Max printable width for this product (Zebra TLP 2844 head = 104 mm).
  static const int maxWidthHmm = 10400;

  static bool isValidSize(int w, int h) =>
      w >= Limits.minCanvas &&
      w <= maxWidthHmm &&
      h >= Limits.minCanvas &&
      h <= Limits.maxCanvasHeight;

  Future<String> createBlank({
    required String name,
    required int width,
    required int height,
  }) async {
    if (!isValidSize(width, height)) throw RangeError('invalid label size');
    final doc = LabelDocument(
      id: _uuid.v4(),
      name: name.trim().isEmpty ? 'Label' : name.trim(),
      canvas: LabelCanvas(width: width, height: height),
    );
    await _designs.create(doc);
    return doc.id;
  }

  Future<String> createFromTemplate(LabelTemplate t, {String? name}) async {
    final doc = t.instantiate(id: _uuid.v4(), name: name);
    await _designs.create(doc, categoryId: 'cat_${t.category.key}');
    return doc.id;
  }

  /// Imports a `.slabel` file as a *new* design (fresh id). Throws
  /// [SlabelIntegrityException] for tampered or invalid files.
  Future<String> importSlabel(List<int> bytes) async {
    final content = _pkg.decode(bytes);
    for (final a in content.assets.values) {
      await _assets.put(a);
    }
    final doc = content.document.copyWith(id: _uuid.v4());
    await _designs.create(doc);
    return doc.id;
  }

  Future<File> exportSlabel(String designId) async {
    final files = _files;
    if (files == null) throw StateError('file store unavailable');
    final doc = await _designs.load(designId);
    if (doc == null) throw StateError('design not found');
    final assetIds = {
      for (final e in doc.elements)
        if (e is ImageElement) e.assetId,
    };
    final bytes = _pkg.encode(doc, assets: await _assets.getAll(assetIds));
    final name = '${FileStore.safeName(doc.name)}-${FileStore.timestamp(DateTime.now())}.slabel';
    return files.writeAtomic('exports', name, bytes);
  }

  /// `.slabel` files the user placed in (or exported to) the app folder.
  Future<List<File>> importCandidates() async {
    final files = _files;
    if (files == null) return const [];
    return [...await files.list('imports', '.slabel'), ...await files.list('exports', '.slabel')];
  }

  Future<void> delete(String id) => _designs.softDelete(id);
  Future<void> undelete(String id) => _designs.undelete(id);
}

final designServiceProvider = Provider<DesignService>(
  (ref) => DesignService(
    ref.watch(designRepositoryProvider),
    ref.watch(assetRepositoryProvider),
    ref.watch(fileStoreProvider),
  ),
);
