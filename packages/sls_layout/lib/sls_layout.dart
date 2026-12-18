/// Smart Label System editor engine: commands, history, snapping,
/// variable-data merge and built-in templates. Pure Dart.
library;

export 'src/commands/arrange_commands.dart';
export 'src/commands/command.dart';
export 'src/commands/copy_commands.dart';
export 'src/commands/element_commands.dart';
export 'src/editor/editor_engine.dart';
export 'src/editor/editor_state.dart';
export 'src/editor/resize.dart';
export 'src/history/history.dart';
export 'src/merge/formatters.dart';
export 'src/merge/merge_engine.dart';
export 'src/snapping/snap_engine.dart';
export 'src/templates/template_builder.dart';
export 'src/templates/template_catalog.dart';
export 'src/templates/template_gallery.dart';
export 'src/variables/dates.dart';
export 'src/variables/merge_context.dart';
export 'src/variables/sample_data.dart';
export 'src/variables/template_text.dart';
export 'src/variables/variable_steps.dart' show variableStep, systemFieldNames;
