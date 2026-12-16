import 'package:sls_core/sls_core.dart';
import 'package:sls_layout/sls_layout.dart';

/// Replaces the whole document in one undo step (assistant auto-fixes,
/// which may move, resize or restyle several elements at once). The id is
/// kept so a fix can never redirect autosave to another design.
class ReplaceDocument extends EditorCommand {
  const ReplaceDocument(this.document, {this.label = 'fix'});
  final LabelDocument document;
  @override
  final String label;

  @override
  EditorState apply(EditorState s) {
    if (identical(document, s.document)) return s;
    return s.copyWith(document: document.copyWith(id: s.document.id));
  }
}
