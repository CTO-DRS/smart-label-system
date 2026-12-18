import 'package:sls_core/sls_core.dart';

import '../encode/label_encoder.dart';
import '../model/printer_profile.dart';
import '../raster/memory.dart';
import '../raster/mono_bitmap.dart';
import 'geometry.dart';
import 'native_rules.dart';
import 'plan.dart';

/// `auto`: native commands where the printer can do it, bitmaps for the rest
/// (hybrid). `fullRaster`: the whole label as one bitmap.
enum PlanMode { auto, fullRaster }

/// Decides, per element, native command vs bitmap and assembles a
/// [PrintPlan]. Pure Dart: the bitmap comes from a [LabelRasterizer].
///
/// Ordering rule: "the printer will process lines, text, boxes, and most bar
/// codes in command sequence … and then graphics last" (EPL Programming
/// Guide p.34). A `GW` block is written over whatever is under it, so a
/// native element that overlaps a bitmap block is rasterized too.
class PrintPlanner {
  PrintPlanner({
    required this.printer,
    required this.profile,
    this.mode = PlanMode.auto,
    int? memoryBytes,
  }) : memoryBytes = memoryBytes ?? printer.imageMemoryBytes;

  final PrinterInfo printer;
  final PrinterProfile profile;
  final PlanMode mode;
  final int memoryBytes;

  /// Resolution, head width and image memory all come from [printer]
  /// (203/300/600 dpi or any value the profile holds); nothing is fixed here.
  int get dpi => printer.dpi;

  /// What the printer's language can draw natively.
  LanguageCapabilities get capabilities => capabilitiesOf(printer.language);

  /// [mode], forced to full raster for languages without native commands.
  PlanMode get effectiveMode => capabilities.rasterOnly ? PlanMode.fullRaster : mode;

  /// Label width/length in dots from the media profile, capped at the head.
  int get widthDots {
    final w = hmmToDots(profile.widthHmm, dpi);
    return w > printer.maxWidthDots ? printer.maxWidthDots : w;
  }

  int get heightDots => hmmToDots(profile.heightHmm, dpi);

  /// Step 1 (pure): native or raster for every element.
  List<ElementDecision> decide(LabelDocument doc) {
    _checkSize(doc);
    final elements = doc.paintOrder.where((e) => e.visible).toList();
    if (effectiveMode == PlanMode.fullRaster) {
      final why = mode == PlanMode.fullRaster ? 'full_raster' : 'language_raster_only';
      return [for (final e in elements) ElementDecision(e.id, ElementPath.raster, why)];
    }
    final caps = capabilities;
    final dx = profile.offsetXDots, dy = profile.offsetYDots;
    final decisions = <String, ElementDecision>{};
    final natives = <String, PlanItem>{};
    for (final e in elements) {
      var r = nativeFor(e, dpi, dx, dy);
      if (r.item != null && !_supported(r.item!, caps)) {
        r = (item: null, reason: 'not_native_${printer.language.name}');
      }
      if (r.item != null) natives[e.id] = r.item!;
      decisions[e.id] = ElementDecision(
        e.id,
        r.item == null ? ElementPath.raster : ElementPath.native,
        r.reason,
      );
    }
    // Overlap rule, tested against the dots each native command really
    // covers (a box outline only covers its four edges) and the merged bitmap
    // blocks. Each pass only turns natives into rasters, so it ends.
    var changed = true;
    while (changed) {
      changed = false;
      final blocks = [
        for (final b in _blocks(doc, decisions.values)) (x: b.x + dx, y: b.y + dy, w: b.w, h: b.h),
      ];
      if (blocks.isEmpty) break;
      for (final d in decisions.values.toList()) {
        if (d.path != ElementPath.native) continue;
        final covered = itemRects(natives[d.elementId]!, dpi);
        if (covered.any((c) => blocks.any((b) => rectsIntersect(b, c)))) {
          decisions[d.elementId] = ElementDecision(
            d.elementId,
            ElementPath.raster,
            'overlaps_bitmap',
          );
          changed = true;
        }
      }
    }
    // Hybrid only pays off when its bitmaps are smaller than the full label.
    final anyNative = decisions.values.any((d) => d.path == ElementPath.native);
    if (!anyNative) return [for (final e in elements) decisions[e.id]!];
    final blocks = _blocks(doc, decisions.values);
    final hybridBytes = blocks.fold(0, (a, r) => a + MemoryEstimate.packedBytes(r.w, r.h));
    if (hybridBytes >= MemoryEstimate.packedBytes(widthDots, heightDots)) {
      return [
        for (final e in elements) ElementDecision(e.id, ElementPath.raster, 'hybrid_not_smaller'),
      ];
    }
    return [for (final e in elements) decisions[e.id]!];
  }

  /// Bytes of `GW` bitmap data the [decisions] will send for [doc] (the
  /// merged raster blocks, or the whole label for full raster). Pure: no
  /// rendering, so a batch can be checked record by record.
  int rasterPayloadBytes(LabelDocument doc, List<ElementDecision> decisions) {
    if (decisions.isEmpty || decisions.every((d) => d.path == ElementPath.native)) return 0;
    final full = MemoryEstimate.packedBytes(widthDots, heightDots);
    if (effectiveMode == PlanMode.fullRaster) return full;
    return _blocks(doc, decisions).fold(0, (a, r) => a + MemoryEstimate.packedBytes(r.w, r.h));
  }

  /// Ids the rasterizer must draw for [decisions].
  static Set<String> rasterIds(List<ElementDecision> decisions) => {
    for (final d in decisions)
      if (d.path == ElementPath.raster) d.elementId,
  };

  /// Step 2: builds the plan. [raster] is the label rendered at [dpi] with
  /// only [rasterIds] drawn; required when any decision is raster.
  PrintPlan assemble(LabelDocument doc, List<ElementDecision> decisions, MonoBitmap? raster) {
    _checkSize(doc);
    final byId = {for (final e in doc.elements) e.id: e};
    final dx = profile.offsetXDots, dy = profile.offsetYDots;
    final items = <PlanItem>[];
    for (final d in decisions) {
      if (d.path != ElementPath.native) continue;
      final item = nativeFor(byId[d.elementId]!, dpi, dx, dy).item;
      if (item == null) {
        throw StateError('decision ${d.elementId} no longer native');
      }
      items.add(item);
    }
    final full = decisions.isNotEmpty && decisions.every((d) => d.path == ElementPath.raster);
    final needRaster = decisions.any((d) => d.path == ElementPath.raster);
    if (needRaster) {
      if (raster == null) throw ArgumentError('raster bitmap required');
      final rects = full && effectiveMode == PlanMode.fullRaster
          ? [(x: 0, y: 0, w: raster.width, h: raster.height)]
          : _blocks(doc, decisions);
      for (final r in rects) {
        final block = _placeBlock(raster, r, dx, dy);
        if (block != null) items.add(block);
      }
    }
    return PrintPlan(
      dpi: dpi,
      widthDots: widthDots,
      heightDots: heightDots,
      items: items,
      decisions: decisions,
      imageBufferBytes: MemoryEstimate.packedBytes(widthDots, heightDots),
      memoryBytes: memoryBytes,
    );
  }

  /// Convenience: decide → rasterize → assemble.
  Future<PrintPlan> plan(LabelDocument doc, LabelRasterizer rasterizer) async {
    final decisions = decide(doc);
    final ids = rasterIds(decisions);
    final raster = ids.isEmpty ? null : await rasterizer.rasterize(doc, dpi: dpi, only: ids);
    return assemble(doc, decisions, raster);
  }

  static bool _supported(PlanItem item, LanguageCapabilities c) => switch (item) {
    NativeText() => c.nativeText,
    NativeBarcode(:final symbology) =>
      c.nativeBarcode && (symbology != BarcodeSymbology.gs1128 || c.nativeGs1),
    NativeMatrix() => c.nativeGs1,
    NativeFill() || NativeBox() => c.nativeShapes,
    RasterBlock() => true,
  };

  void _checkSize(LabelDocument doc) {
    // Compared in dots: the head is a whole number of dots.
    if (hmmToDots(doc.canvas.width, dpi) > printer.maxWidthDots) {
      throw PlanningException(
        'label.too_wide',
        'Label is ${doc.canvas.width / 100} mm wide; the print head is '
            '${printer.maxWidthHmm / 100} mm.',
      );
    }
    final need = MemoryEstimate.packedBytes(widthDots, heightDots);
    if (need > memoryBytes) {
      throw PlanningException(
        'memory.image_buffer',
        'Label needs a $need-byte image buffer; printer memory is set to '
            '$memoryBytes bytes. Use a shorter label or raise the memory setting '
            'if your printer has more.',
      );
    }
  }

  List<DotRect> _blocks(LabelDocument doc, Iterable<ElementDecision> decisions) {
    final byId = {for (final e in doc.elements) e.id: e};
    final rects = <DotRect>[];
    for (final d in decisions) {
      if (d.path != ElementPath.raster) continue;
      final r = clipRect(
        frameBounds(byId[d.elementId]!.frame, dpi, pad: 2),
        hmmToDots(doc.canvas.width, dpi),
        hmmToDots(doc.canvas.height, dpi),
      );
      if (r != null) rects.add(r);
    }
    return mergeRects(rects);
  }

  RasterBlock? _placeBlock(MonoBitmap raster, DotRect r, int dx, int dy) {
    var sx = r.x, sy = r.y, w = r.w, h = r.h;
    var tx = sx + dx, ty = sy + dy;
    if (tx < 0) {
      sx -= tx;
      w += tx;
      tx = 0;
    }
    if (ty < 0) {
      sy -= ty;
      h += ty;
      ty = 0;
    }
    if (tx + w > widthDots) w = widthDots - tx;
    if (ty + h > heightDots) h = heightDots - ty;
    if (w <= 0 || h <= 0) return null;
    final bmp = raster.crop(sx, sy, w, h);
    if (bmp.isBlank) return null;
    // crop() rounds the width up to whole bytes; never past the label edge.
    if (tx + bmp.width > alignTo8(widthDots)) return null;
    return RasterBlock(tx, ty, bmp);
  }
}
