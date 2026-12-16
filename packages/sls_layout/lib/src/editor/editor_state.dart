import 'dart:math';

import 'package:meta/meta.dart';
import 'package:sls_core/sls_core.dart';

/// Immutable editor snapshot: the document plus the current selection.
///
/// History stores whole snapshots. Because [LabelDocument] is immutable and
/// unchanged elements are shared between snapshots, this costs little memory
/// and makes undo/redo exact.
@immutable
class EditorState {
  EditorState({required this.document, Set<String> selection = const {}})
    : selection = Set.unmodifiable(selection.where((id) => document.elementById(id) != null));

  final LabelDocument document;
  final Set<String> selection;

  EditorState copyWith({LabelDocument? document, Set<String>? selection}) =>
      EditorState(document: document ?? this.document, selection: selection ?? this.selection);

  List<LabelElement> get selectedElements => [
    for (final e in document.elements)
      if (selection.contains(e.id)) e,
  ];

  /// Bounding box of the selection, or `null` if nothing is selected.
  Frame? get selectionBounds {
    final sel = selectedElements;
    return sel.isEmpty ? null : Frame.union(sel.map((e) => e.frame));
  }
}

/// Produces unique element / group ids.
abstract interface class IdGenerator {
  String next(String prefix);
}

/// Random ids (`prefix_` + 12 hex chars) from a secure RNG.
class RandomIdGenerator implements IdGenerator {
  RandomIdGenerator([Random? random]) : _random = random ?? Random.secure();
  final Random _random;

  @override
  String next(String prefix) {
    final b = StringBuffer('${prefix}_');
    for (var i = 0; i < 12; i++) {
      b.write(_random.nextInt(16).toRadixString(16));
    }
    return b.toString();
  }
}

/// Deterministic ids for tests: `prefix1`, `prefix2`, ...
class SequentialIdGenerator implements IdGenerator {
  int _n = 0;
  @override
  String next(String prefix) => '$prefix${++_n}';
}
