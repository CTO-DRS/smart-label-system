import 'package:sls_core/sls_core.dart';

import '../editor/editor_state.dart';
import 'command.dart';

/// Adds an element on top of the stack and selects it.
class AddElement extends EditorCommand {
  const AddElement(this.element, {this.select = true});
  final LabelElement element;
  final bool select;

  @override
  String get label => 'add';

  @override
  EditorState apply(EditorState s) {
    final doc = s.document;
    if (doc.elementById(element.id) != null) {
      throw ArgumentError('duplicate element id ${element.id}');
    }
    final e = element.withCommon(zIndex: doc.elements.isEmpty ? 0 : doc.maxZ + 1);
    return s.copyWith(
      document: doc.copyWith(elements: [...doc.elements, e]),
      selection: select ? {e.id} : s.selection,
    );
  }
}

/// Removes unlocked elements and drops groups left empty.
class RemoveElements extends EditorCommand {
  const RemoveElements(this.ids);
  final Set<String> ids;

  @override
  String get label => 'remove';

  @override
  EditorState apply(EditorState s) {
    final doc = s.document;
    final victims = {
      for (final e in doc.elements)
        if (ids.contains(e.id) && !e.locked) e.id,
    };
    if (victims.isEmpty) return s;
    final kept = [
      for (final e in doc.elements)
        if (!victims.contains(e.id)) e,
    ];
    return s.copyWith(
      document: pruneEmptyGroups(doc.copyWith(elements: kept)),
      selection: s.selection.difference(victims),
    );
  }
}

/// Moves unlocked elements by (dx, dy) hmm.
class MoveElements extends EditorCommand {
  const MoveElements(this.ids, this.dx, this.dy, {this.mergeKey});
  final Set<String> ids;
  final int dx;
  final int dy;
  @override
  final String? mergeKey;

  @override
  String get label => 'move';

  @override
  EditorState apply(EditorState s) {
    if (dx == 0 && dy == 0) return s;
    final movable = _unlocked(s.document, ids);
    if (movable.isEmpty) return s;
    return s.copyWith(
      document: s.document.mapElements(
        movable,
        (e) => e.withCommon(frame: e.frame.translate(dx, dy)),
      ),
    );
  }
}

/// Sets absolute frames (resize, rotate, nudge from the inspector).
class SetFrames extends EditorCommand {
  const SetFrames(this.frames, {this.mergeKey, this.label = 'frame'});
  final Map<String, Frame> frames;
  @override
  final String? mergeKey;
  @override
  final String label;

  @override
  EditorState apply(EditorState s) {
    final targets = _unlocked(s.document, frames.keys.toSet());
    var changed = false;
    final doc = s.document.mapElements(targets, (e) {
      final f = frames[e.id]!;
      if (f.width < 0 || f.height < 0) {
        throw ArgumentError('negative size for ${e.id}');
      }
      if (f == e.frame) return e;
      changed = true;
      return e.withCommon(frame: f);
    });
    return changed ? s.copyWith(document: doc) : s;
  }
}

/// Rotates unlocked elements to an absolute angle (degrees, clockwise).
class RotateElements extends EditorCommand {
  const RotateElements(this.ids, this.degrees, {this.mergeKey});
  final Set<String> ids;
  final double degrees;
  @override
  final String? mergeKey;

  @override
  String get label => 'rotate';

  @override
  EditorState apply(EditorState s) {
    final r = normalizeRotation(degrees);
    final targets = _unlocked(s.document, ids);
    final frames = {
      for (final id in targets) id: s.document.elementById(id)!.frame.copyWith(rotation: r),
    };
    return SetFrames(frames, mergeKey: mergeKey, label: label).apply(s);
  }
}

/// Replaces elements by id (inspector edits). A locked element only accepts
/// a replacement that unlocks it.
class UpdateElements extends EditorCommand {
  const UpdateElements(this.replacements, {this.mergeKey});
  final List<LabelElement> replacements;
  @override
  final String? mergeKey;

  @override
  String get label => 'update';

  @override
  EditorState apply(EditorState s) {
    final byId = {for (final e in replacements) e.id: e};
    var changed = false;
    final next = <LabelElement>[];
    for (final e in s.document.elements) {
      final r = byId[e.id];
      if (r == null || r == e || (e.locked && r.locked)) {
        next.add(e);
        continue;
      }
      if (r.kind != e.kind) throw ArgumentError('kind change for ${e.id}');
      changed = true;
      next.add(r);
    }
    return changed ? s.copyWith(document: s.document.copyWith(elements: next)) : s;
  }
}

/// Locks or unlocks elements.
class SetLocked extends EditorCommand {
  const SetLocked(this.ids, {required this.locked});
  final Set<String> ids;
  final bool locked;

  @override
  String get label => locked ? 'lock' : 'unlock';

  @override
  EditorState apply(EditorState s) {
    final targets = [
      for (final e in s.document.elements)
        if (ids.contains(e.id) && e.locked != locked) e.id,
    ];
    if (targets.isEmpty) return s;
    return s.copyWith(
      document: s.document.mapElements(targets, (e) => e.withCommon(locked: locked)),
    );
  }
}

/// Changes canvas size (elements keep their absolute positions).
class ResizeCanvas extends EditorCommand {
  const ResizeCanvas(this.width, this.height);
  final int width;
  final int height;

  @override
  String get label => 'canvas';

  @override
  EditorState apply(EditorState s) {
    if (width < Limits.minCanvas ||
        width > Limits.maxCanvasWidth ||
        height < Limits.minCanvas ||
        height > Limits.maxCanvasHeight) {
      throw RangeError('canvas size out of range: $width x $height');
    }
    final c = s.document.canvas;
    if (c.width == width && c.height == height) return s;
    return s.copyWith(
      document: s.document.copyWith(
        canvas: c.copyWith(width: width, height: height),
      ),
    );
  }
}

/// Renames the document.
class RenameDocument extends EditorCommand {
  const RenameDocument(this.name);
  final String name;

  @override
  String get label => 'rename';

  @override
  EditorState apply(EditorState s) {
    final n = name.trim();
    if (n.isEmpty || n.length > Limits.maxNameLength) {
      throw ArgumentError.value(name, 'name');
    }
    if (n == s.document.name) return s;
    return s.copyWith(document: s.document.copyWith(name: n));
  }
}

Set<String> _unlocked(LabelDocument doc, Set<String> ids) => {
  for (final e in doc.elements)
    if (ids.contains(e.id) && !e.locked) e.id,
};

/// Removes groups that no longer have any member.
LabelDocument pruneEmptyGroups(LabelDocument doc) {
  final used = {for (final e in doc.elements) ?e.groupId};
  final groups = [
    for (final g in doc.groups)
      if (used.contains(g.id)) g,
  ];
  return groups.length == doc.groups.length ? doc : doc.copyWith(groups: groups);
}
