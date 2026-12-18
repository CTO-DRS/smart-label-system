import 'package:meta/meta.dart';
import 'package:sls_core/sls_core.dart';

import '../epl2/epl2_types.dart';
import '../model/print_request.dart';
import '../raster/mono_bitmap.dart';

/// How one element will be produced.
enum ElementPath { native, raster }

/// The planner's decision for one element, with a reason code for the UI and
/// the job log (e.g. `non_ascii`, `qr_not_native`, `overlaps_bitmap`).
@immutable
class ElementDecision {
  const ElementDecision(this.elementId, this.path, this.reason);
  final String elementId;
  final ElementPath path;
  final String reason;

  @override
  String toString() => '$elementId:${path.name}($reason)';
}

/// One thing to put on the label, positioned in printer dots (offsets
/// already applied).
@immutable
sealed class PlanItem {
  const PlanItem(this.x, this.y);
  final int x, y;
}

/// Resident-font text (EPL2 `A`, ZPL `^A0`).
class NativeText extends PlanItem {
  const NativeText(super.x, super.y, this.text, this.font, this.multiplier);
  final String text;
  final Epl2Font font;
  final int multiplier;
}

/// Printer-generated linear bar code (EPL2 `B`, ZPL `^B*`).
class NativeBarcode extends PlanItem {
  const NativeBarcode(
    super.x,
    super.y, {
    required this.symbology,
    required this.data,
    required this.moduleDots,
    required this.heightDots,
    required this.humanReadable,
  });
  final BarcodeSymbology symbology;

  /// Data as sent to the printer (GTINs without their check digit; the
  /// printer computes it).
  final String data;
  final int moduleDots, heightDots;
  final bool humanReadable;
}

/// Filled black rectangle (EPL2 `LO`, ZPL `^GB` with full thickness).
/// A GS1 DataMatrix drawn by the printer (ZPL `^BX`, TSPL `DMATRIX`):
/// [size]×[size] modules of [moduleDots]; [data] is the bracketed GS1
/// element string.
class NativeMatrix extends PlanItem {
  const NativeMatrix(
    super.x,
    super.y, {
    required this.data,
    required this.moduleDots,
    required this.size,
  });
  final String data;
  final int moduleDots, size;
}

class NativeFill extends PlanItem {
  const NativeFill(super.x, super.y, this.width, this.height);
  final int width, height;
}

/// Rectangle outline (EPL2 `X`, ZPL `^GB`).
class NativeBox extends PlanItem {
  const NativeBox(super.x, super.y, this.width, this.height, this.thickness);
  final int width, height, thickness;
}

/// Bitmap block (EPL2 `GW`, ZPL `^GFA`).
class RasterBlock extends PlanItem {
  const RasterBlock(super.x, super.y, this.bitmap);
  final MonoBitmap bitmap;
}

/// Everything needed to encode one label, plus the numbers the UI shows.
@immutable
class PrintPlan {
  PrintPlan({
    required this.dpi,
    required this.widthDots,
    required this.heightDots,
    required List<PlanItem> items,
    required List<ElementDecision> decisions,
    required this.imageBufferBytes,
    required this.memoryBytes,
  }) : items = List.unmodifiable(items),
       decisions = List.unmodifiable(decisions);

  final int dpi, widthDots, heightDots;
  final List<PlanItem> items;
  final List<ElementDecision> decisions;

  /// Printer image buffer needed for this label size.
  final int imageBufferBytes;

  /// Printer image memory the plan was checked against.
  final int memoryBytes;

  int get gwPayloadBytes =>
      items.whereType<RasterBlock>().fold(0, (a, b) => a + b.bitmap.bits.length);

  PrintPath get path {
    final raster = items.any((i) => i is RasterBlock);
    final native = items.any((i) => i is! RasterBlock);
    if (raster && native) return PrintPath.hybrid;
    return raster ? PrintPath.raster : PrintPath.native;
  }
}

/// A label that cannot be printed as configured, with a stable code.
class PlanningException implements Exception {
  PlanningException(this.code, this.message);
  final String code;
  final String message;
  @override
  String toString() => 'PlanningException($code): $message';
}
