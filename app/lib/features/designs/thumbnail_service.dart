import 'dart:typed_data';
import 'dart:ui' as ui;

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:sls_core/sls_core.dart';

import '../../app/providers.dart';
import '../../designsystem/label_preview.dart';
import '../editor/presentation/canvas/label_painter.dart';
import '../editor/presentation/canvas/view_transform.dart';

/// Renders design previews to PNG with the editor's label painter and caches
/// them in `designs.thumbnail`. Best-effort: a failure never affects saving.
class ThumbnailService {
  ThumbnailService(this._store);
  final Future<void> Function(String id, Uint8List png) _store;

  static Future<Uint8List> render(LabelDocument doc, {double maxSide = 360}) async {
    final d = LabelPreview.onPaper(doc);
    final ratio = d.canvas.width / d.canvas.height;
    final size = ratio >= 1 ? Size(maxSide, maxSide / ratio) : Size(maxSide * ratio, maxSide);
    final rec = ui.PictureRecorder();
    LabelPainter(
      document: d,
      view: ViewTransform.fit(d.canvas.width, d.canvas.height, size, padding: 6),
      showGrid: false,
      gridSize: 100,
      guides: const [],
      dark: false,
    ).paint(Canvas(rec), size);
    final img = await rec.endRecording().toImage(size.width.ceil(), size.height.ceil());
    try {
      final data = await img.toByteData(format: ui.ImageByteFormat.png);
      return data!.buffer.asUint8List();
    } finally {
      img.dispose();
    }
  }

  Future<void> refresh(LabelDocument doc) async {
    try {
      await _store(doc.id, await render(doc));
    } on Object {
      // Cache only; the live preview is used when no thumbnail exists.
    }
  }
}

/// `false` in widget tests (image encoding needs real async).
final thumbnailsEnabledProvider = Provider<bool>((ref) => true);

final thumbnailServiceProvider = Provider<ThumbnailService?>(
  (ref) => ref.watch(thumbnailsEnabledProvider)
      ? ThumbnailService(ref.watch(designRepositoryProvider).setThumbnail)
      : null,
);
