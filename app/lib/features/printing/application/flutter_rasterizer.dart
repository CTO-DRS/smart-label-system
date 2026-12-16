import 'dart:ui' as ui;

import 'package:flutter/material.dart';
import 'package:sls_core/sls_core.dart';
import 'package:sls_printing/sls_printing.dart';

import '../../../data/repositories/asset_repository.dart';
import '../../editor/presentation/canvas/element_renderer.dart';
import '../../editor/presentation/canvas/label_painter.dart';

/// Renders a label with Flutter's own text engine (correct Arabic shaping and
/// RTL) at printer resolution and converts it to 1 bit: hard threshold for
/// text, shapes and bar codes, Floyd–Steinberg for photos.
class FlutterLabelRasterizer implements LabelRasterizer {
  FlutterLabelRasterizer({this.images = const {}, this.thresholdLevel = 128});

  /// Decoded image assets by id.
  final Map<String, ui.Image> images;
  final int thresholdLevel;

  @override
  Future<MonoBitmap> rasterize(LabelDocument doc, {required int dpi, Set<String>? only}) async {
    final w = hmmToDots(doc.canvas.width, dpi), h = hmmToDots(doc.canvas.height, dpi);
    final want = only ?? {for (final e in doc.elements) e.id};
    final photoIds = {
      for (final e in doc.elements)
        if (e is ImageElement && want.contains(e.id)) e.id,
    };
    final crispIds = want.difference(photoIds);
    final out = MonoBitmap(w, h);
    if (crispIds.isNotEmpty) {
      out.blitOr(threshold(await _render(doc, dpi, w, h, crispIds), level: thresholdLevel), 0, 0);
    }
    if (photoIds.isNotEmpty) {
      out.blitOr(floydSteinberg(await _render(doc, dpi, w, h, photoIds)), 0, 0);
    }
    return out;
  }

  Future<GrayImage> _render(LabelDocument doc, int dpi, int w, int h, Set<String> ids) async {
    final rec = ui.PictureRecorder();
    final canvas = Canvas(rec);
    canvas.drawRect(Rect.fromLTWH(0, 0, w.toDouble(), h.toDouble()), Paint()..color = Colors.white);
    final k = dpi / hmmPerInch;
    canvas.scale(k);
    paintElements(
      canvas,
      doc,
      ElementRenderer(images: images, hmmPerDot: 1 / k),
      only: ids,
    );
    final picture = rec.endRecording();
    final img = await picture.toImage(w, h);
    picture.dispose();
    final data = await img.toByteData(format: ui.ImageByteFormat.rawRgba);
    img.dispose();
    return GrayImage.fromRgba(w, h, data!.buffer.asUint8List());
  }
}

/// Decodes the image assets [doc] uses (missing assets are skipped and render
/// as the placeholder).
Future<Map<String, ui.Image>> decodeAssets(AssetRepository repo, LabelDocument doc) async {
  final out = <String, ui.Image>{};
  for (final e in doc.elements) {
    if (e is! ImageElement || out.containsKey(e.assetId)) continue;
    final a = await repo.get(e.assetId);
    if (a == null) continue;
    final codec = await ui.instantiateImageCodec(a.bytes);
    out[e.assetId] = (await codec.getNextFrame()).image;
  }
  return out;
}
