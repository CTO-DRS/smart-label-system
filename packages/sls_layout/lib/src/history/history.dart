import '../editor/editor_state.dart';

class _Entry {
  _Entry(this.state, this.label, this.mergeKey);
  final EditorState state;
  final String label;
  final String? mergeKey;
}

/// Bounded undo/redo stacks of [EditorState] snapshots.
///
/// When the undo stack exceeds [limit] the oldest entry is dropped.
/// Consecutive records with the same non-null merge key collapse into one
/// step until [seal] is called (used for continuous drags).
class History {
  History({this.limit = 100}) : assert(limit > 0);

  final int limit;
  final List<_Entry> _undo = [];
  final List<_Entry> _redo = [];
  bool _sealed = true;

  bool get canUndo => _undo.isNotEmpty;
  bool get canRedo => _redo.isNotEmpty;
  int get undoDepth => _undo.length;
  int get redoDepth => _redo.length;
  String? get nextUndoLabel => _undo.isEmpty ? null : _undo.last.label;
  String? get nextRedoLabel => _redo.isEmpty ? null : _redo.last.label;

  /// Records that the editor moved away from [before] via [label].
  void record(EditorState before, String label, {String? mergeKey}) {
    _redo.clear();
    if (!_sealed && mergeKey != null && _undo.isNotEmpty && _undo.last.mergeKey == mergeKey) {
      return; // keep the earliest "before" of the merged run
    }
    _undo.add(_Entry(before, label, mergeKey));
    if (_undo.length > limit) _undo.removeAt(0);
    _sealed = mergeKey == null;
  }

  /// Ends the current merge run.
  void seal() => _sealed = true;

  /// Returns the state to restore, pushing [current] on the redo stack.
  EditorState? undo(EditorState current) {
    if (_undo.isEmpty) return null;
    final e = _undo.removeLast();
    _redo.add(_Entry(current, e.label, null));
    _sealed = true;
    return e.state;
  }

  EditorState? redo(EditorState current) {
    if (_redo.isEmpty) return null;
    final e = _redo.removeLast();
    _undo.add(_Entry(current, e.label, null));
    if (_undo.length > limit) _undo.removeAt(0);
    _sealed = true;
    return e.state;
  }

  void clear() {
    _undo.clear();
    _redo.clear();
    _sealed = true;
  }
}
