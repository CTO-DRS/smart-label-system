import 'dart:convert';

import '../document/elements.dart';
import '../document/frame.dart';
import '../document/label_document.dart';
import '../document/style.dart';
import 'json_reader.dart';
import 'migrations.dart';

/// Current document schema identifier.
const String labelSchemaV1 = 'sls.label/v1';

/// Encodes/decodes [LabelDocument] to/from JSON with schema versioning.
///
/// Decoding runs [SchemaMigrator] first, so older schema versions are
/// upgraded before parsing. Unknown schemas or malformed content throw
/// [FormatException].
class DocumentCodec {
  const DocumentCodec({this.migrator = SchemaMigrator.standard});

  final SchemaMigrator migrator;

  Map<String, Object?> toJson(LabelDocument doc) => {
    'schema': labelSchemaV1,
    'id': doc.id,
    'name': doc.name,
    'canvas': doc.canvas.toJson(),
    'elements': [for (final e in doc.elements) elementToJson(e)],
    if (doc.groups.isNotEmpty) 'groups': [for (final g in doc.groups) g.toJson()],
    if (doc.meta.isNotEmpty) 'meta': doc.meta,
  };

  String encode(LabelDocument doc) => jsonEncode(toJson(doc));

  LabelDocument decode(String source) {
    final Object? raw;
    try {
      raw = jsonDecode(source);
    } on FormatException catch (e) {
      throw FormatException('invalid JSON: ${e.message}');
    }
    return fromJson(JsonReader.of(raw, r'$').map);
  }

  LabelDocument fromJson(Map<String, Object?> json) {
    final migrated = migrator.migrate(json);
    final r = JsonReader(migrated);
    final schema = r.str('schema', maxLength: 64);
    if (schema != labelSchemaV1) {
      throw FormatException('unsupported schema "$schema"');
    }
    final canvas = r.object('canvas');
    final meta = r.objectOrNull('meta');
    return LabelDocument(
      id: r.str('id', maxLength: 128),
      name: r.str('name', maxLength: 500),
      canvas: LabelCanvas(
        width: canvas.integer('w'),
        height: canvas.integer('h'),
        cornerRadius: canvas.intOr('radius', 0),
        background: canvas.intOr('bg', 0xFFFFFFFF),
      ),
      elements: [
        for (final (i, e) in r.list('elements', maxLength: 10000).indexed)
          elementFromJson(
            JsonReader.of(
              e,
              r'$.elements'
              '[$i]',
            ),
          ),
      ],
      groups: [
        for (final (i, g) in r.listOrEmpty('groups').indexed)
          _group(
            JsonReader.of(
              g,
              r'$.groups'
              '[$i]',
            ),
          ),
      ],
      meta: meta == null
          ? const {}
          : {for (final k in meta.map.keys) k: meta.str(k, maxLength: 2000)},
    );
  }

  static ElementGroup _group(JsonReader g) =>
      ElementGroup(id: g.str('id', maxLength: 128), name: g.strOrNull('name'));

  static Map<String, Object?> elementToJson(LabelElement e) {
    final c = e.common;
    return {
      'kind': e.kind.name,
      'id': c.id,
      'frame': c.frame.toJson(),
      if (c.zIndex != 0) 'z': c.zIndex,
      if (c.locked) 'locked': true,
      if (!c.visible) 'visible': false,
      if (c.groupId != null) 'group': c.groupId,
      if (c.name != null) 'name': c.name,
      'style': c.style.toJson(),
      if (c.binding != null) 'binding': c.binding!.toJson(),
      'props': e.propsJson(),
    };
  }

  static LabelElement elementFromJson(JsonReader r) {
    final kind = r.enumValue('kind', ElementKind.values);
    final f = r.object('frame');
    final s = r.objectOrNull('style');
    final b = r.objectOrNull('binding');
    final rot = f.numOr('rot', 0);
    if (rot < 0 || rot >= 360) {
      throw FormatException('${f.path}.rot: out of range');
    }
    final common = ElementCommon(
      id: r.str('id', maxLength: 128),
      frame: Frame(
        x: f.integer('x'),
        y: f.integer('y'),
        width: f.integer('w'),
        height: f.integer('h'),
        rotation: rot,
      ),
      zIndex: r.intOr('z', 0),
      locked: r.boolean('locked'),
      visible: r.boolean('visible', fallback: true),
      groupId: r.strOrNull('group', maxLength: 128),
      name: r.strOrNull('name', maxLength: 200),
      style: s == null ? ElementStyle.defaults : _style(s),
      binding: b == null
          ? null
          : DataBinding(
              field: b.str('field', maxLength: 128),
              format: b.strOrNull('format', maxLength: 500),
            ),
    );
    final p = r.objectOrNull('props') ?? JsonReader(const {}, '${r.path}.props');
    return switch (kind) {
      ElementKind.text => TextElement(
        common,
        text: p.str('text'),
        maxLines: p.intOrNull('maxLines'),
        required: p.boolean('required'),
      ),
      ElementKind.image => ImageElement(
        common,
        assetId: p.str('asset', maxLength: 128),
        fit: p.enumValue('fit', ImageFit.values, fallback: ImageFit.contain),
      ),
      ElementKind.barcode => BarcodeElement(
        common,
        symbology: p.enumValue('symbology', BarcodeSymbology.values),
        data: p.str('data', maxLength: 1000),
        showText: p.boolean('showText', fallback: true),
      ),
      ElementKind.qr => QrElement(
        common,
        data: p.str('data', maxLength: 10000),
        errorCorrection: p.enumValue('ec', QrErrorCorrection.values, fallback: QrErrorCorrection.m),
        symbology: p.enumValue('sym', MatrixSymbology.values, fallback: MatrixSymbology.qr),
      ),
      ElementKind.rect => RectElement(common, cornerRadius: p.intOr('radius', 0)),
      ElementKind.ellipse => EllipseElement(common),
      ElementKind.line => LineElement(common),
    };
  }

  static ElementStyle _style(JsonReader s) => ElementStyle(
    strokeColor: s.intOr('stroke', 0xFF000000),
    fillColor: s.intOrNull('fill'),
    strokeWidth: s.intOr('strokeW', 25),
    fontSizePt: s.numOr('font', 10),
    bold: s.boolean('bold'),
    italic: s.boolean('italic'),
    align: s.enumValue('align', TextAlignment.values, fallback: TextAlignment.start),
    direction: s.enumValue('dir', TextDir.values, fallback: TextDir.auto),
    fontFamily: s.strOrNull('family', maxLength: 128),
  );
}
