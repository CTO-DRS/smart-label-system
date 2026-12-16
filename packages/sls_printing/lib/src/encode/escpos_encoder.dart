import 'dart:typed_data';

import '../escpos/escpos_builder.dart';
import '../model/printer_profile.dart';
import '../planner/plan.dart';
import 'label_encoder.dart';

/// [LabelEncoder] for ESC/POS receipt-class printers: `ESC @`, then each
/// label as a full-width raster image (`GS v 0`), repeated per copy, each
/// followed by a feed-and-cut when [cut] is on (printers without a cutter
/// ignore or reject `GS V`; turn [cut] off for them). ESC/POS has no label
/// size or gap sensing: the label length is the image height.
class EscPosEncoder implements LabelEncoder {
  const EscPosEncoder({this.cut = true});
  final bool cut;

  @override
  PrinterLanguage get language => PrinterLanguage.escpos;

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
    final b = EscPosBuilder()..initialize();
    for (var i = 0; i < plans.length; i++) {
      final label = composeLabel(plans[i]);
      for (var n = 0; n < counts[i]; n++) {
        b.raster(label);
        if (cut) {
          b.feedAndCut();
        } else {
          b.feedLines(1);
        }
      }
    }
    return b.takeBytes();
  }
}
