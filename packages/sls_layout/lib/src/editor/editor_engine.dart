import 'package:sls_core/sls_core.dart';

import '../commands/arrange_commands.dart';
import '../commands/command.dart';
import '../commands/copy_commands.dart';
import '../commands/element_commands.dart';
import '../history/history.dart';
import 'editor_state.dart';

/// The editing session for one document: current state, history,
/// selection helpers and clipboard. Pure Dart; UI layers wrap it.
class EditorEngine {
  EditorEngine(LabelDocument document, {int historyLimit = 100, IdGenerator? ids})
    : _state = EditorState(document: document),
      history = History(limit: historyLimit),
      ids = ids ?? RandomIdGenerator();

  EditorState _state;
  final History history;
  final IdGenerator ids;

  /// Offset applied to duplicates and pastes (1 mm).
  static const int pasteOffset = 100;

  EditorState get state => _state;
  LabelDocument get document => _state.document;
  Set<String> get selection => _state.selection;

  /// Runs [command]. Returns `true` if the document or selection changed.
  bool execute(EditorCommand command) {
    final before = _state;
    final after = command.apply(before);
    if (identical(after, before)) return false;
    history.record(before, command.label, mergeKey: command.mergeKey);
    _state = after;
    return true;
  }

  /// Ends a merge run (call when a drag gesture ends).
  void endGesture() => history.seal();

  bool undo() {
    final s = history.undo(_state);
    if (s == null) return false;
    _state = s;
    return true;
  }

  bool redo() {
    final s = history.redo(_state);
    if (s == null) return false;
    _state = s;
    return true;
  }

  /// Replaces the document without history (e.g. after loading).
  void reset(LabelDocument document) {
    _state = EditorState(document: document);
    history.clear();
  }

  // ---- selection (not recorded in history) ----

  void select(Iterable<String> ids, {bool additive = false}) {
    final next = additive ? {..._state.selection, ...ids} : ids.toSet();
    _state = _state.copyWith(selection: expandToGroups(next));
  }

  void toggle(String id) {
    final group = expandToGroups({id});
    final next = _state.selection.contains(id)
        ? _state.selection.difference(group)
        : {..._state.selection, ...group};
    _state = _state.copyWith(selection: next);
  }

  void selectAll() =>
      _state = _state.copyWith(selection: {for (final e in document.elements) e.id});

  void clearSelection() => _state = _state.copyWith(selection: const {});

  /// Adds every member of any group touched by [ids].
  Set<String> expandToGroups(Set<String> ids) {
    final groups = {
      for (final e in document.elements)
        if (ids.contains(e.id) && e.groupId != null) e.groupId!,
    };
    if (groups.isEmpty) return ids;
    return {
      ...ids,
      for (final e in document.elements)
        if (groups.contains(e.groupId)) e.id,
    };
  }

  // ---- convenience wrappers over commands ----

  bool deleteSelection() => execute(RemoveElements(selection));

  bool duplicateSelection() =>
      execute(InsertCopies(_state.selectedElements, ids: ids, dx: pasteOffset, dy: pasteOffset));

  String? copySelection() {
    final sel = _state.selectedElements;
    return sel.isEmpty ? null : ElementClipboard.encode(sel);
  }

  /// Pastes clipboard text. Returns `false` when it is not a valid payload.
  bool paste(String clipboardText) {
    final els = ElementClipboard.decode(clipboardText);
    if (els == null || els.isEmpty) return false;
    return execute(InsertCopies(els, ids: ids, dx: pasteOffset, dy: pasteOffset));
  }

  bool groupSelection() => execute(GroupElements(selection, groupId: ids.next('grp')));

  bool ungroupSelection() => execute(UngroupElements(selection));

  bool nudge(int dx, int dy) => execute(MoveElements(selection, dx, dy, mergeKey: 'nudge'));
}
