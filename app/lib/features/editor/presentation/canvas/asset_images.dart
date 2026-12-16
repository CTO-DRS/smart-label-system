import 'dart:ui' as ui;

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:sls_core/sls_core.dart';

import '../../../../app/providers.dart';

/// Decodes every image asset a document references (cached per asset id).
final _decodedAssetProvider = FutureProvider.family<ui.Image?, String>((ref, id) async {
  final asset = await ref.watch(assetRepositoryProvider).get(id);
  if (asset == null) return null;
  final codec = await ui.instantiateImageCodec(asset.bytes);
  final frame = await codec.getNextFrame();
  return frame.image;
});

/// Key = sorted, comma-joined asset ids (see [assetKey]).
final assetImagesProvider = FutureProvider.autoDispose.family<Map<String, ui.Image>, String>((
  ref,
  key,
) async {
  final ids = key.isEmpty ? const <String>[] : key.split(',');
  final out = <String, ui.Image>{};
  for (final id in ids) {
    final img = await ref.watch(_decodedAssetProvider(id).future);
    if (img != null) out[id] = img;
  }
  return out;
});

/// Stable key for the image assets used by [doc].
String assetKey(LabelDocument doc) {
  final ids = {
    for (final e in doc.elements)
      if (e is ImageElement) e.assetId,
  }.toList()..sort();
  return ids.join(',');
}
