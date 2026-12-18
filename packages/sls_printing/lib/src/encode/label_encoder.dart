import 'dart:typed_data';

import 'package:meta/meta.dart';

import '../model/printer_profile.dart';
import '../planner/plan.dart';
import '../raster/mono_bitmap.dart';
import 'cpcl_encoder.dart';
import 'epl2_encoder.dart';
import 'escpos_encoder.dart';
import 'tspl_encoder.dart';
import 'zpl_encoder.dart';

/// What a command language can draw by itself. The planner only emits native
/// items the language supports; everything else becomes a bitmap. A language
/// with no native support is planned as one full-label bitmap.
@immutable
class LanguageCapabilities {
  const LanguageCapabilities({
    required this.nativeText,
    required this.nativeBarcode,
    required this.nativeShapes,
    this.nativeGs1 = false,
  });

  /// Resident-font text laid out with the EPL2 font metrics the planner uses.
  final bool nativeText;

  /// Printer-generated linear bar codes (Code 128/39, EAN-13/8, UPC-A).
  final bool nativeBarcode;

  /// Filled bars and box outlines.
  final bool nativeShapes;

  /// GS1-128 (FNC1) and GS1 DataMatrix commands, verified per language:
  /// ZPL `^BC` `>8` / `^BX` `_1` (Zebra article 000015447 and the `^BX`
  /// page of the ZPL guide), TSPL `128M` `!102` / `DMATRIX` `~1` (TSPL/TSPL2
  /// manual pp.62–64, 76–79). EPL2 and CPCL are not verified: bitmap.
  final bool nativeGs1;

  bool get rasterOnly => !nativeText && !nativeBarcode && !nativeShapes;

  static const rasterOnlyCaps = LanguageCapabilities(
    nativeText: false,
    nativeBarcode: false,
    nativeShapes: false,
  );
}

/// Capabilities per language. TSPL resident fonts have different cell sizes
/// from EPL2 ("The internal font (font #1~#5) pitch between TSPL and TSPL2 is
/// different", TSPL/TSPL2 Programming Manual p.115), so TSPL text goes as a
/// bitmap while its bar codes and shapes stay native.
LanguageCapabilities capabilitiesOf(PrinterLanguage l) => switch (l) {
  PrinterLanguage.epl2 => const LanguageCapabilities(
    nativeText: true,
    nativeBarcode: true,
    nativeShapes: true,
  ),
  PrinterLanguage.zpl => const LanguageCapabilities(
    nativeText: true,
    nativeBarcode: true,
    nativeShapes: true,
    nativeGs1: true,
  ),
  PrinterLanguage.tspl => const LanguageCapabilities(
    nativeText: false,
    nativeBarcode: true,
    nativeShapes: true,
    nativeGs1: true,
  ),
  PrinterLanguage.raster ||
  PrinterLanguage.escpos ||
  PrinterLanguage.cpcl ||
  PrinterLanguage.systemDriver => LanguageCapabilities.rasterOnlyCaps,
};

/// Turns print plans into the byte stream of one printer language.
abstract interface class LabelEncoder {
  PrinterLanguage get language;
  LanguageCapabilities get capabilities;

  /// One job: setup, then every plan with its copy count ([copiesPerPlan]
  /// wins over [copies] when given).
  Uint8List encode(
    List<PrintPlan> plans,
    PrinterProfile profile, {
    int copies = 1,
    List<int>? copiesPerPlan,
  });
}

/// The encoder for [l], or null for [PrinterLanguage.systemDriver] (which
/// sends an image through the OS instead of bytes).
LabelEncoder? encoderFor(PrinterLanguage l, {bool escposCut = true}) => switch (l) {
  PrinterLanguage.epl2 => const Epl2Encoder(),
  PrinterLanguage.raster => const Epl2Encoder(raster: true),
  PrinterLanguage.zpl => const ZplEncoder(),
  PrinterLanguage.tspl => const TsplEncoder(),
  PrinterLanguage.escpos => EscPosEncoder(cut: escposCut),
  PrinterLanguage.cpcl => const CpclEncoder(),
  PrinterLanguage.systemDriver => null,
};

/// Copy count per plan; validates the inputs every encoder shares.
List<int> resolveCopies(List<PrintPlan> plans, int copies, List<int>? copiesPerPlan) {
  if (plans.isEmpty) throw ArgumentError('no labels');
  if (copiesPerPlan != null && copiesPerPlan.length != plans.length) {
    throw ArgumentError('copiesPerPlan length');
  }
  final out = copiesPerPlan ?? List.filled(plans.length, copies);
  if (out.any((n) => n < 1)) throw RangeError('copies must be >= 1');
  return out;
}

/// The whole label as one bitmap (offsets already in the plan): bitmap
/// blocks, filled bars and box outlines. Used by raster-only languages and
/// the system driver. Native text and bar codes cannot be drawn here; the
/// planner never emits them for a raster-only language.
MonoBitmap composeLabel(PrintPlan plan) {
  final out = MonoBitmap(plan.widthDots, plan.heightDots);
  for (final item in plan.items) {
    switch (item) {
      case RasterBlock():
        out.blitOr(item.bitmap, item.x, item.y);
      case NativeFill():
        out.fillRect(item.x, item.y, item.width, item.height);
      case NativeBox():
        final t = item.thickness;
        out
          ..fillRect(item.x, item.y, item.width, t)
          ..fillRect(item.x, item.y + item.height - t, item.width, t)
          ..fillRect(item.x, item.y, t, item.height)
          ..fillRect(item.x + item.width - t, item.y, t, item.height);
      case NativeText() || NativeBarcode() || NativeMatrix():
        throw StateError('native ${item.runtimeType} in a raster-only plan');
    }
  }
  return out;
}
