import 'dart:convert';

import 'package:sls_core/sls_core.dart';

import '../editor/editor_state.dart';
import 'command.dart';

/// Inserts copies of [elements] with fresh ids, offset by (dx, dy), on top
/// of the stack, and selects them. Group membership is preserved among the
/// copies (each source group maps to one new group). Used by duplicate and
/// paste.
class InsertCopies extends EditorCommand {
  const InsertCopies(this.elements, {required this.ids, this.dx = 0, this.dy = 0});
  final List<LabelElement> elements;
  final IdGenerator ids;
  final int dx;
  final int dy;

  @override
  String get label => 'insert_copies';

  @override
  EditorState apply(EditorState s) {
    if (elements.isEmpty) return s;
    final doc = s.document;
    final taken = {for (final e in doc.elements) e.id};
    final groupMap = <String, String>{};
    final newGroups = <ElementGroup>[];
    var z = doc.elements.isEmpty ? 0 : doc.maxZ + 1;
    final sorted = [...elements]..sort((a, b) => a.zIndex.compareTo(b.zIndex));
    final copies = <LabelElement>[];
    for (final e in sorted) {
      String id;
      do {
        id = ids.next('el');
      } while (!taken.add(id));
      String? gid;
      if (e.groupId != null) {
        gid = groupMap.putIfAbsent(e.groupId!, () {
          final g = ids.next('grp');
          final src = doc.groups.where((x) => x.id == e.groupId).firstOrNull;
          newGroups.add(ElementGroup(id: g, name: src?.name));
          return g;
        });
      }
      copies.add(
        e.withCommon(
          id: id,
          frame: e.frame.translate(dx, dy),
          zIndex: z++,
          locked: false,
          groupId: () => gid,
        ),
      );
    }
    return s.copyWith(
      document: doc.copyWith(
        elements: [...doc.elements, ...copies],
        groups: [...doc.groups, ...newGroups],
      ),
      selection: {for (final c in copies) c.id},
    );
  }
}

/// Serializes elements for the clipboard and parses them back safely.
abstract final class ElementClipboard {
  static const String format = 'sls.clipboard/v1';

  static String encode(Iterable<LabelElement> elements) => jsonEncode({
    'format': format,
    'elements': [for (final e in elements) DocumentCodec.elementToJson(e)],
  });

  /// Returns `null` for anything that is not a valid clipboard payload.
  static List<LabelElement>? decode(String text) {
    try {
      final r = JsonReader.of(jsonDecode(text), 'clipboard');
      if (r.str('format', maxLength: 64) != format) return null;
      return [
        for (final (i, e) in r.list('elements', maxLength: Limits.maxElements).indexed)
          DocumentCodec.elementFromJson(JsonReader.of(e, 'clipboard[$i]')),
      ];
    } on FormatException {
      return null;
    }
  }
}
