/// Offline Arabic assistant (pure Dart): design advisor with auto-fixes,
/// Arabic/English intent parsing, rule-based label generation, and a
/// pluggable (disabled by default) LLM provider interface.
library;

export 'src/advisor/design_advisor.dart';
export 'src/advisor/messages.dart';
export 'src/advisor/rules_codes.dart' show quietZoneModules, minModuleHmm;
export 'src/advisor/rules_layout.dart' show fitIntoSafeArea;
export 'src/advisor/suggestion.dart';
export 'src/advisor/text_metrics.dart';
export 'src/arabic_normalizer.dart';
export 'src/expiry/expiry_engine.dart';
export 'src/guidance/checklist.dart';
export 'src/guidance/guidance_engine.dart';
export 'src/guidance/guidance_facts.dart';
export 'src/guidance/guidance_memory.dart';
export 'src/guidance/guidance_rules.dart';
export 'src/guidance/help_center.dart';
export 'src/intent/assistant_plan.dart';
export 'src/intent/design_generator.dart';
export 'src/intent/intent.dart';
export 'src/intent/intent_parser.dart';
export 'src/palette/command_palette.dart';
export 'src/products/product_fill.dart';
export 'src/provider/assistant_provider.dart';
export 'src/wizard/barcode_tools.dart';
export 'src/wizard/layout_variants.dart';
export 'src/wizard/question_graph.dart';
export 'src/wizard/variant_scoring.dart';
export 'src/wizard/wizard_answers.dart';
export 'src/wizard/wizard_session.dart';
export 'src/ocr/ocr_mapping.dart';
export 'src/ocr/ocr_pack.dart';
export 'src/ocr/tesseract_lines.dart';
export 'src/sizing/label_size_advisor.dart';
