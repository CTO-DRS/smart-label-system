import 'package:sls_core/sls_core.dart';

import '../editor/editor_state.dart';
import 'command.dart';
import 'element_commands.dart';

enum AlignMode { left, centerH, right, top, centerV, bottom }

/// Aligns elements. With one element (or [toCanvas]) it aligns to the
/// canvas; otherwise to the bounding box of the given elements.
class AlignElements extends EditorCommand {
  const AlignElements(this.ids, this.mode, {this.toCanvas = false});
  final Set<String> ids;
  final AlignMode mode;
  final bool toCanvas;

  @override
  String get label => 'align';

  @override
  EditorState apply(EditorState s) {
    final doc = s.document;
    final all = [
      for (final e in doc.elements)
        if (ids.contains(e.id)) e,
    ];
    if (all.isEmpty) return s;
    final ref = (toCanvas || all.length == 1)
        ? Frame(x: 0, y: 0, width: doc.canvas.width, height: doc.canvas.height)
        : Frame.union(all.map((e) => e.frame));
    final frames = <String, Frame>{};
    for (final e in all.where((e) => !e.locked)) {
      final f = e.frame;
      frames[e.id] = switch (mode) {
        AlignMode.left => f.copyWith(x: ref.left),
        AlignMode.right => f.copyWith(x: ref.right - f.width),
        AlignMode.centerH => f.copyWith(x: ref.left + (ref.width - f.width) ~/ 2),
        AlignMode.top => f.copyWith(y: ref.top),
        AlignMode.bottom => f.copyWith(y: ref.bottom - f.height),
        AlignMode.centerV => f.copyWith(y: ref.top + (ref.height - f.height) ~/ 2),
      };
    }
    return SetFrames(frames, label: label).apply(s);
  }
}

enum DistributeAxis { horizontal, vertical }

/// Spaces 3+ elements so the gaps between them are equal. The outermost
/// elements stay in place. Locked elements count as fixed anchors only when
/// they are the outermost ones; locked inner elements are not moved.
class DistributeElements extends EditorCommand {
  const DistributeElements(this.ids, this.axis);
  final Set<String> ids;
  final DistributeAxis axis;

  @override
  String get label => 'distribute';

  @override
  EditorState apply(EditorState s) {
    final els = [
      for (final e in s.document.elements)
        if (ids.contains(e.id)) e,
    ];
    if (els.length < 3) return s;
    final h = axis == DistributeAxis.horizontal;
    int start(LabelElement e) => h ? e.frame.left : e.frame.top;
    int size(LabelElement e) => h ? e.frame.width : e.frame.height;
    els.sort((a, b) => start(a).compareTo(start(b)));
    final first = start(els.first);
    final last = start(els.last) + size(els.last);
    final total = els.fold<int>(0, (t, e) => t + size(e));
    final gaps = els.length - 1;
    final free = last - first - total;
    var pos = first;
    final frames = <String, Frame>{};
    for (var i = 0; i < els.length; i++) {
      final e = els[i];
      if (i > 0 && i < els.length - 1 && !e.locked) {
        frames[e.id] = h ? e.frame.copyWith(x: pos) : e.frame.copyWith(y: pos);
      }
      // Distribute the remainder one hmm at a time to the first gaps.
      final gap = free ~/ gaps + (i < free.remainder(gaps) ? 1 : 0);
      pos += size(e) + gap;
    }
    return SetFrames(frames, label: label).apply(s);
  }
}

enum ZOrderOp { bringToFront, sendToBack, bringForward, sendBackward }

/// Re-stacks elements. z-indices are renumbered 0..n-1 in paint order.
class ReorderElements extends EditorCommand {
  const ReorderElements(this.ids, this.op);
  final Set<String> ids;
  final ZOrderOp op;

  @override
  String get label => 'zorder';

  @override
  EditorState apply(EditorState s) {
    final order = s.document.paintOrder;
    final sel = [
      for (final e in order)
        if (ids.contains(e.id)) e,
    ];
    if (sel.isEmpty) return s;
    final rest = [
      for (final e in order)
        if (!ids.contains(e.id)) e,
    ];
    List<LabelElement> next;
    switch (op) {
      case ZOrderOp.bringToFront:
        next = [...rest, ...sel];
      case ZOrderOp.sendToBack:
        next = [...sel, ...rest];
      case ZOrderOp.bringForward:
        next = [...order];
        for (var i = next.length - 2; i >= 0; i--) {
          if (ids.contains(next[i].id) && !ids.contains(next[i + 1].id)) {
            final t = next[i];
            next[i] = next[i + 1];
            next[i + 1] = t;
          }
        }
      case ZOrderOp.sendBackward:
        next = [...order];
        for (var i = 1; i < next.length; i++) {
          if (ids.contains(next[i].id) && !ids.contains(next[i - 1].id)) {
            final t = next[i];
            next[i] = next[i - 1];
            next[i - 1] = t;
          }
        }
    }
    final z = {for (var i = 0; i < next.length; i++) next[i].id: i};
    var changed = false;
    final els = [
      for (final e in s.document.elements)
        if (e.zIndex == z[e.id]) e else _setZ(e, z[e.id]!, () => changed = true),
    ];
    return changed ? s.copyWith(document: s.document.copyWith(elements: els)) : s;
  }

  static LabelElement _setZ(LabelElement e, int z, void Function() mark) {
    mark();
    return e.withCommon(zIndex: z);
  }
}

/// Groups 2+ elements into a new group (leaving any previous group).
class GroupElements extends EditorCommand {
  const GroupElements(this.ids, {required this.groupId, this.name});
  final Set<String> ids;
  final String groupId;
  final String? name;

  @override
  String get label => 'group';

  @override
  EditorState apply(EditorState s) {
    final doc = s.document;
    final members = [
      for (final e in doc.elements)
        if (ids.contains(e.id)) e.id,
    ];
    if (members.length < 2) return s;
    if (doc.groups.any((g) => g.id == groupId)) {
      throw ArgumentError('group id exists: $groupId');
    }
    final next = doc
        .mapElements(members, (e) => e.withCommon(groupId: () => groupId))
        .copyWith(
          groups: [
            ...doc.groups,
            ElementGroup(id: groupId, name: name),
          ],
        );
    return s.copyWith(document: pruneEmptyGroups(next));
  }
}

/// Dissolves the groups that any of [ids] belong to.
class UngroupElements extends EditorCommand {
  const UngroupElements(this.ids);
  final Set<String> ids;

  @override
  String get label => 'ungroup';

  @override
  EditorState apply(EditorState s) {
    final doc = s.document;
    final groups = {
      for (final e in doc.elements)
        if (ids.contains(e.id) && e.groupId != null) e.groupId!,
    };
    if (groups.isEmpty) return s;
    final members = [
      for (final e in doc.elements)
        if (groups.contains(e.groupId)) e.id,
    ];
    final next = doc.mapElements(members, (e) => e.withCommon(groupId: () => null));
    return s.copyWith(document: pruneEmptyGroups(next));
  }
}
