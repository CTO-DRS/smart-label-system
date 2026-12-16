import 'package:meta/meta.dart';

import 'elements.dart';

/// Physical label canvas (in hmm).
@immutable
class LabelCanvas {
  const LabelCanvas({
    required this.width,
    required this.height,
    this.cornerRadius = 0,
    this.background = 0xFFFFFFFF,
  });

  final int width;
  final int height;
  final int cornerRadius;
  final int background;

  LabelCanvas copyWith({int? width, int? height, int? cornerRadius, int? background}) =>
      LabelCanvas(
        width: width ?? this.width,
        height: height ?? this.height,
        cornerRadius: cornerRadius ?? this.cornerRadius,
        background: background ?? this.background,
      );

  Map<String, Object?> toJson() => {
    'w': width,
    'h': height,
    if (cornerRadius != 0) 'radius': cornerRadius,
    'bg': background,
  };

  @override
  bool operator ==(Object other) =>
      other is LabelCanvas &&
      other.width == width &&
      other.height == height &&
      other.cornerRadius == cornerRadius &&
      other.background == background;

  @override
  int get hashCode => Object.hash(width, height, cornerRadius, background);
}

/// A named group of elements. Membership is stored on each element's
/// `groupId`; the group record carries the group's own metadata.
@immutable
class ElementGroup {
  const ElementGroup({required this.id, this.name});

  final String id;
  final String? name;

  Map<String, Object?> toJson() => {'id': id, if (name != null) 'name': name};

  @override
  bool operator ==(Object other) => other is ElementGroup && other.id == id && other.name == name;

  @override
  int get hashCode => Object.hash(id, name);
}

/// The printer-independent label design.
@immutable
class LabelDocument {
  LabelDocument({
    required this.id,
    required this.name,
    required this.canvas,
    List<LabelElement> elements = const [],
    List<ElementGroup> groups = const [],
    Map<String, String> meta = const {},
  }) : elements = List.unmodifiable(elements),
       groups = List.unmodifiable(groups),
       meta = Map.unmodifiable(meta);

  final String id;
  final String name;
  final LabelCanvas canvas;

  /// Elements in insertion order. Paint order is [paintOrder].
  final List<LabelElement> elements;
  final List<ElementGroup> groups;

  /// Free-form string metadata (e.g. `templateId`).
  final Map<String, String> meta;

  LabelDocument copyWith({
    String? id,
    String? name,
    LabelCanvas? canvas,
    List<LabelElement>? elements,
    List<ElementGroup>? groups,
    Map<String, String>? meta,
  }) => LabelDocument(
    id: id ?? this.id,
    name: name ?? this.name,
    canvas: canvas ?? this.canvas,
    elements: elements ?? this.elements,
    groups: groups ?? this.groups,
    meta: meta ?? this.meta,
  );

  LabelElement? elementById(String id) {
    for (final e in elements) {
      if (e.id == id) return e;
    }
    return null;
  }

  /// Elements sorted by zIndex (stable: ties keep insertion order).
  List<LabelElement> get paintOrder {
    final indexed = [for (var i = 0; i < elements.length; i++) (i, elements[i])];
    indexed.sort((a, b) {
      final c = a.$2.zIndex.compareTo(b.$2.zIndex);
      return c != 0 ? c : a.$1.compareTo(b.$1);
    });
    return [for (final p in indexed) p.$2];
  }

  int get maxZ => elements.fold(0, (m, e) => e.zIndex > m ? e.zIndex : m);
  int get minZ => elements.isEmpty
      ? 0
      : elements.fold(elements.first.zIndex, (m, e) => e.zIndex < m ? e.zIndex : m);

  List<LabelElement> membersOf(String groupId) => [
    for (final e in elements)
      if (e.groupId == groupId) e,
  ];

  /// Replaces elements by id using [update]; untouched ids are kept as-is.
  LabelDocument mapElements(Iterable<String> ids, LabelElement Function(LabelElement) update) {
    final set = ids.toSet();
    return copyWith(elements: [for (final e in elements) set.contains(e.id) ? update(e) : e]);
  }

  @override
  bool operator ==(Object other) {
    if (other is! LabelDocument) return false;
    if (other.id != id || other.name != name || other.canvas != canvas) {
      return false;
    }
    return _listEq(other.elements, elements) &&
        _listEq(other.groups, groups) &&
        _mapEq(other.meta, meta);
  }

  @override
  int get hashCode =>
      Object.hash(id, name, canvas, Object.hashAll(elements), Object.hashAll(groups));
}

bool _listEq<T>(List<T> a, List<T> b) {
  if (a.length != b.length) return false;
  for (var i = 0; i < a.length; i++) {
    if (a[i] != b[i]) return false;
  }
  return true;
}

bool _mapEq(Map<String, String> a, Map<String, String> b) {
  if (a.length != b.length) return false;
  for (final e in a.entries) {
    if (b[e.key] != e.value) return false;
  }
  return true;
}
