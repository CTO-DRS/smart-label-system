import 'dart:typed_data';

import '../epl2/epl2_builder.dart';
import '../epl2/epl2_types.dart';
import '../model/printer_profile.dart';
import '../planner/geometry.dart';
import '../planner/native_rules.dart';
import '../planner/plan.dart';
import 'label_encoder.dart';

/// [LabelEncoder] for EPL2. With [raster] the planner sends the whole label
/// as one `GW` bitmap (language `raster`).
class Epl2Encoder implements LabelEncoder {
  const Epl2Encoder({this.raster = false});
  final bool raster;

  @override
  PrinterLanguage get language => raster ? PrinterLanguage.raster : PrinterLanguage.epl2;

  @override
  LanguageCapabilities get capabilities => capabilitiesOf(language);

  @override
  Uint8List encode(
    List<PrintPlan> plans,
    PrinterProfile profile, {
    int copies = 1,
    List<int>? copiesPerPlan,
  }) => encodeEpl2(plans, profile, copies: copies, copiesPerPlan: copiesPerPlan);
}

/// Turns plans into one EPL2 job: printer setup once, then one image per
/// plan (`N` … `P`). Setup commands come before `N` as the guide requires:
/// "All printer configuration commands should be issued prior to issuing the
/// N command" (EPL Programming Guide p.122).
Uint8List encodeEpl2(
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
  final first = plans.first;
  final b = Epl2Builder(dpi: first.dpi);
  b
    ..lineFeed()
    ..labelWidth(first.widthDots)
    ..formLength(first.heightDots, epl2Media(profile, first.dpi))
    ..speed(profile.speed)
    ..density(profile.density)
    ..printDirection(fromTop: profile.direction == PrintDirection.topFirst);
  for (final plan in plans) {
    final n = copiesPerPlan?[index++] ?? copies;
    b.clearImageBuffer();
    for (final item in plan.items) {
      _item(b, item);
    }
    b.print(n);
  }
  return b.takeBytes();
}

/// `Q` media parameters from a profile (p.139). The gap is clamped to the
/// accepted 16/18–240 dots.
Epl2Media epl2Media(PrinterProfile p, int dpi) {
  final minGap = dpi >= 300 ? 18 : 16;
  final gap = hmmToDots(p.gapHmm, dpi).clamp(minGap, 240);
  return switch (p.media) {
    MediaType.gap => Epl2Gap(gap),
    MediaType.blackMark => Epl2BlackMark(gap, 0),
    MediaType.continuous => const Epl2Continuous(),
  };
}

void _item(Epl2Builder b, PlanItem item) {
  switch (item) {
    case NativeText():
      b.text(
        item.x,
        item.y,
        item.text,
        font: item.font,
        hMul: item.multiplier,
        vMul: item.multiplier,
      );
    case NativeBarcode():
      final type = epl2BarcodeFor(item.symbology);
      // Code 39 wide:narrow 2:1 matches the editor preview encoder; the
      // value is ignored for types whose Table 1 p6 column is "N" (p.53).
      final wide = (item.moduleDots * 2).clamp(2, 30);
      b.barcode(
        item.x,
        item.y,
        type,
        item.data,
        narrow: item.moduleDots,
        wide: wide,
        height: item.heightDots,
        humanReadable: item.humanReadable,
      );
    case NativeMatrix():
      // EPL2 has no Data Matrix command; the planner never emits this.
      throw StateError('EPL2 cannot draw a native Data Matrix');
    case NativeFill():
      b.lineBlack(item.x, item.y, item.width, item.height);
    case NativeBox():
      b.box(item.x, item.y, item.thickness, item.x + item.width, item.y + item.height);
    case RasterBlock():
      b.graphic(item.x, item.y, item.bitmap);
  }
}
