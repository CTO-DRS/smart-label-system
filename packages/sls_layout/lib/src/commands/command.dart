import '../editor/editor_state.dart';

/// A reversible editing operation.
///
/// Commands are pure: [apply] returns a new [EditorState] and never mutates
/// its input. Undo is handled by the history storing the previous snapshot,
/// so commands do not implement an inverse themselves. Returning the *same*
/// instance means "no change" and nothing is recorded.
abstract class EditorCommand {
  const EditorCommand();

  /// Short machine label, e.g. `move`, shown in history/debug logs.
  String get label;

  /// Consecutive commands with the same non-null key collapse into one undo
  /// step until the history is sealed (e.g. while dragging).
  String? get mergeKey => null;

  EditorState apply(EditorState state);
}
