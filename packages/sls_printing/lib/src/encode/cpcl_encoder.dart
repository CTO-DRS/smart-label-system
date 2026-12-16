import 'dart:typed_data';

import '../cpcl/cpcl_builder.dart';
import '../model/printer_profile.dart';
import '../planner/plan.dart';
import 'label_encoder.dart';

/// [LabelEncoder] for CPCL (optional, bitmap only): one session per label,
/// quantity = copies (chunks of 1024), `FORM` unless the media is
/// continuous.
class CpclEncoder implements LabelEncoder {
  const CpclEncoder();

  @override
  PrinterLanguage get language => PrinterLanguage.cpcl;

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
    final b = CpclBuilder();
    for (var i = 0; i < plans.length; i++) {
      final label = composeLabel(plans[i]);
      for (var left = counts[i]; left > 0; left -= 1024) {
        b
          ..start(heightDots: plans[i].heightDots, quantity: left > 1024 ? 1024 : left)
          ..graphic(0, 0, label);
        if (profile.media != MediaType.continuous) b.form();
        b.print();
      }
    }
    return b.takeBytes();
  }
}
