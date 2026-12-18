import 'dart:typed_data';

import 'package:sls_core/sls_core.dart';

import '../model/printer_profile.dart';
import '../barcode/gs1_128.dart';
import '../field_sanitizer.dart';
import '../planner/plan.dart';
import '../tspl/tspl_builder.dart';
import 'label_encoder.dart';

/// [LabelEncoder] for TSC TSPL/TSPL2: setup once (SIZE, GAP/BLINE, SPEED,
/// DENSITY, DIRECTION), then per label `CLS` … `PRINT 1,n`. Bar codes and
/// shapes are native; text arrives as bitmaps (see [capabilitiesOf]).
class TsplEncoder implements LabelEncoder {
  const TsplEncoder();

  @override
  PrinterLanguage get language => PrinterLanguage.tspl;

  @override
  LanguageCapabilities get capabilities => capabilitiesOf(language);

  @override
  Uint8List encode(
    List<PrintPlan> plans,
    PrinterProfile profile, {
    int copies = 1,
    List<int>? copiesPerPlan,
  }) {
    final counts = resolveCopies(plans, copies, copiesPerPlan);
    final b = TsplBuilder()..size(profile.widthHmm, profile.heightHmm);
    switch (profile.media) {
      case MediaType.gap:
        b.gap(profile.gapHmm);
      case MediaType.blackMark:
        b.blackLine(profile.gapHmm);
      case MediaType.continuous:
        b.gap(0);
    }
    b
      ..speed(profile.speed.clamp(1, 18))
      ..density(profile.density)
      // Unverified on hardware: DIRECTION 1 is the orientation used by the
      // manual's samples; the profile's direction flips it.
      ..direction(profile.direction == PrintDirection.topFirst ? 1 : 0);
    for (var i = 0; i < plans.length; i++) {
      b.clear();
      for (final item in plans[i].items) {
        _item(b, item);
      }
      b.print(copies: counts[i]);
    }
    return b.takeBytes();
  }

  static void _item(TsplBuilder b, PlanItem item) {
    switch (item) {
      case NativeText():
        // Not emitted by the planner for TSPL (font metrics differ); kept so
        // a plan made for another language still encodes.
        b.text(item.x, item.y, item.text, xMul: item.multiplier, yMul: item.multiplier);
      case NativeBarcode(symbology: BarcodeSymbology.gs1128):
        final data = Gs1128.tsplData(Gs1128.codewords(item.data));
        if (data == null) throw PrinterEncodingException('GS1-128 data has ! or "');
        b.barcode(
          item.x,
          item.y,
          TsplBarcode.code128Manual,
          data,
          height: item.heightDots,
          narrow: item.moduleDots,
          wide: item.moduleDots,
          humanReadable: false,
        );
      case NativeMatrix():
        b.dmatrixGs1(item.x, item.y, item.data, module: item.moduleDots, size: item.size);
      case NativeBarcode():
        final (type, wideRatio) = switch (item.symbology) {
          BarcodeSymbology.code128 => (TsplBarcode.code128, 1),
          // 2:1 matches the editor's Code 39 preview.
          BarcodeSymbology.code39 => (TsplBarcode.code39, 2),
          BarcodeSymbology.ean13 => (TsplBarcode.ean13, 1),
          BarcodeSymbology.ean8 => (TsplBarcode.ean8, 1),
          BarcodeSymbology.upca => (TsplBarcode.upcA, 1),
          BarcodeSymbology.gs1128 => throw StateError('handled above'),
        };
        b.barcode(
          item.x,
          item.y,
          type,
          item.data,
          height: item.heightDots,
          narrow: item.moduleDots,
          wide: item.moduleDots * wideRatio,
          humanReadable: item.humanReadable,
        );
      case NativeFill():
        b.bar(item.x, item.y, item.width, item.height);
      case NativeBox():
        b.box(item.x, item.y, item.x + item.width, item.y + item.height, item.thickness);
      case RasterBlock():
        b.bitmap(item.x, item.y, item.bitmap);
    }
  }
}
