import 'dart:typed_data';

import 'package:sls_core/sls_core.dart';

import '../barcode/gs1_128.dart';
import '../field_sanitizer.dart';
import '../model/printer_profile.dart';
import '../planner/plan.dart';
import '../zpl/zpl_builder.dart';
import 'label_encoder.dart';

/// [LabelEncoder] for ZPL II.
class ZplEncoder implements LabelEncoder {
  const ZplEncoder();

  @override
  PrinterLanguage get language => PrinterLanguage.zpl;

  @override
  LanguageCapabilities get capabilities => capabilitiesOf(language);

  @override
  Uint8List encode(
    List<PrintPlan> plans,
    PrinterProfile profile, {
    int copies = 1,
    List<int>? copiesPerPlan,
  }) => encodeZpl(plans, profile, copies: copies, copiesPerPlan: copiesPerPlan);
}

/// Turns plans into ZPL II formats (one `^XA … ^XZ` per plan). Basic: for
/// future ZPL printers; native text maps the EPL2 font cell height to the
/// scalable font `^A0`.
Uint8List encodeZpl(
  List<PrintPlan> plans,
  PrinterProfile profile, {
  int copies = 1,
  List<int>? copiesPerPlan,
}) {
  if (plans.isEmpty) throw ArgumentError('no labels');
  if (copiesPerPlan != null && copiesPerPlan.length != plans.length) {
    throw ArgumentError('copiesPerPlan length');
  }
  var index = 0;
  final z = ZplBuilder()..darkness((profile.density * 2).clamp(0, 30));
  for (final plan in plans) {
    final n = copiesPerPlan?[index++] ?? copies;
    z
      ..start()
      ..labelSize(plan.widthDots, plan.heightDots)
      ..media(switch (profile.media) {
        MediaType.gap => ZplMedia.gap,
        MediaType.blackMark => ZplMedia.mark,
        MediaType.continuous => ZplMedia.continuous,
      })
      ..speed(profile.speed.clamp(1, 14));
    for (final item in plan.items) {
      switch (item) {
        case NativeText():
          final h = item.font.cellHeight(plan.dpi) * item.multiplier;
          z.text(item.x, item.y, item.text, heightDots: h < 10 ? 10 : h);
        case NativeBarcode(symbology: BarcodeSymbology.gs1128):
          final data = Gs1128.zplData(Gs1128.codewords(item.data));
          if (data == null) throw PrinterEncodingException('GS1-128 data has >');
          z.gs1128(item.x, item.y, data, module: item.moduleDots, height: item.heightDots);
        case NativeMatrix():
          z.gs1DataMatrix(
            item.x,
            item.y,
            Gs1Message.parseBracketed(item.data).segments,
            module: item.moduleDots,
            size: item.size,
          );
        case NativeBarcode():
          z.barcode(
            item.x,
            item.y,
            switch (item.symbology) {
              BarcodeSymbology.code128 => ZplBarcode.code128,
              BarcodeSymbology.code39 => ZplBarcode.code39,
              BarcodeSymbology.ean13 => ZplBarcode.ean13,
              BarcodeSymbology.ean8 => ZplBarcode.ean8,
              BarcodeSymbology.upca => ZplBarcode.upcA,
              BarcodeSymbology.gs1128 => throw StateError('handled above'),
            },
            item.data,
            module: item.moduleDots,
            height: item.heightDots,
            humanReadable: item.humanReadable,
          );
        case NativeFill():
          final t = item.width < item.height ? item.width : item.height;
          z.box(item.x, item.y, item.width, item.height, t);
        case NativeBox():
          z.box(item.x, item.y, item.width, item.height, item.thickness);
        case RasterBlock():
          z.graphic(item.x, item.y, item.bitmap);
      }
    }
    z.end(copies: n);
  }
  return z.takeBytes();
}
