import 'package:meta/meta.dart';

import 'frame.dart';
import 'style.dart';

/// Element kinds, also used as the `kind` discriminator in JSON.
enum ElementKind { text, image, barcode, qr, rect, ellipse, line }

/// Fields shared by every element kind.
@immutable
class ElementCommon {
  const ElementCommon({
    required this.id,
    required this.frame,
    this.zIndex = 0,
    this.locked = false,
    this.visible = true,
    this.groupId,
    this.name,
    this.style = ElementStyle.defaults,
    this.binding,
  });

  final String id;
  final Frame frame;
  final int zIndex;
  final bool locked;
  final bool visible;
  final String? groupId;
  final String? name;
  final ElementStyle style;
  final DataBinding? binding;

  ElementCommon copyWith({
    String? id,
    Frame? frame,
    int? zIndex,
    bool? locked,
    bool? visible,
    String? Function()? groupId,
    String? Function()? name,
    ElementStyle? style,
    DataBinding? Function()? binding,
  }) => ElementCommon(
    id: id ?? this.id,
    frame: frame ?? this.frame,
    zIndex: zIndex ?? this.zIndex,
    locked: locked ?? this.locked,
    visible: visible ?? this.visible,
    groupId: groupId == null ? this.groupId : groupId(),
    name: name == null ? this.name : name(),
    style: style ?? this.style,
    binding: binding == null ? this.binding : binding(),
  );

  @override
  bool operator ==(Object other) =>
      other is ElementCommon &&
      other.id == id &&
      other.frame == frame &&
      other.zIndex == zIndex &&
      other.locked == locked &&
      other.visible == visible &&
      other.groupId == groupId &&
      other.name == name &&
      other.style == style &&
      other.binding == binding;

  @override
  int get hashCode =>
      Object.hash(id, frame, zIndex, locked, visible, groupId, name, style, binding);
}

/// Base of all label elements. Immutable; edit with [withCommon] or the
/// kind-specific `copyWith`.
@immutable
sealed class LabelElement {
  const LabelElement(this.common);

  final ElementCommon common;

  ElementKind get kind;

  String get id => common.id;
  Frame get frame => common.frame;
  int get zIndex => common.zIndex;
  bool get locked => common.locked;
  bool get visible => common.visible;
  String? get groupId => common.groupId;
  String? get name => common.name;
  ElementStyle get style => common.style;
  DataBinding? get binding => common.binding;

  /// Returns the same element kind with new common fields.
  LabelElement rebuild(ElementCommon common);

  LabelElement withCommon({
    String? id,
    Frame? frame,
    int? zIndex,
    bool? locked,
    bool? visible,
    String? Function()? groupId,
    String? Function()? name,
    ElementStyle? style,
    DataBinding? Function()? binding,
  }) => rebuild(
    common.copyWith(
      id: id,
      frame: frame,
      zIndex: zIndex,
      locked: locked,
      visible: visible,
      groupId: groupId,
      name: name,
      style: style,
      binding: binding,
    ),
  );

  /// Kind-specific properties used for equality and serialization.
  Map<String, Object?> propsJson();

  @override
  bool operator ==(Object other) =>
      other is LabelElement &&
      other.kind == kind &&
      other.common == common &&
      _mapEq(other.propsJson(), propsJson());

  @override
  int get hashCode => Object.hash(kind, common, propsJson().toString());
}

bool _mapEq(Map<String, Object?> a, Map<String, Object?> b) {
  if (a.length != b.length) return false;
  for (final e in a.entries) {
    if (!b.containsKey(e.key) || b[e.key] != e.value) return false;
  }
  return true;
}

class TextElement extends LabelElement {
  const TextElement(super.common, {required this.text, this.maxLines});

  final String text;

  /// `null` = unlimited (wraps inside the frame).
  final int? maxLines;

  @override
  ElementKind get kind => ElementKind.text;

  @override
  TextElement rebuild(ElementCommon common) => TextElement(common, text: text, maxLines: maxLines);

  TextElement copyWith({String? text, int? Function()? maxLines}) => TextElement(
    common,
    text: text ?? this.text,
    maxLines: maxLines == null ? this.maxLines : maxLines(),
  );

  @override
  Map<String, Object?> propsJson() => {'text': text, if (maxLines != null) 'maxLines': maxLines};
}

enum ImageFit { contain, cover, fill }

class ImageElement extends LabelElement {
  const ImageElement(super.common, {required this.assetId, this.fit = ImageFit.contain});

  /// SHA-256 (hex) of the asset bytes; assets are content-addressed.
  final String assetId;
  final ImageFit fit;

  @override
  ElementKind get kind => ElementKind.image;

  @override
  ImageElement rebuild(ElementCommon common) => ImageElement(common, assetId: assetId, fit: fit);

  ImageElement copyWith({String? assetId, ImageFit? fit}) =>
      ImageElement(common, assetId: assetId ?? this.assetId, fit: fit ?? this.fit);

  @override
  Map<String, Object?> propsJson() => {'asset': assetId, 'fit': fit.name};
}

enum BarcodeSymbology { code128, code39, ean13, ean8, upca }

class BarcodeElement extends LabelElement {
  const BarcodeElement(
    super.common, {
    required this.symbology,
    required this.data,
    this.showText = true,
  });

  final BarcodeSymbology symbology;
  final String data;
  final bool showText;

  @override
  ElementKind get kind => ElementKind.barcode;

  @override
  BarcodeElement rebuild(ElementCommon common) =>
      BarcodeElement(common, symbology: symbology, data: data, showText: showText);

  BarcodeElement copyWith({BarcodeSymbology? symbology, String? data, bool? showText}) =>
      BarcodeElement(
        common,
        symbology: symbology ?? this.symbology,
        data: data ?? this.data,
        showText: showText ?? this.showText,
      );

  @override
  Map<String, Object?> propsJson() => {
    'symbology': symbology.name,
    'data': data,
    'showText': showText,
  };
}

enum QrErrorCorrection { l, m, q, h }

class QrElement extends LabelElement {
  const QrElement(super.common, {required this.data, this.errorCorrection = QrErrorCorrection.m});

  final String data;
  final QrErrorCorrection errorCorrection;

  @override
  ElementKind get kind => ElementKind.qr;

  @override
  QrElement rebuild(ElementCommon common) =>
      QrElement(common, data: data, errorCorrection: errorCorrection);

  QrElement copyWith({String? data, QrErrorCorrection? errorCorrection}) => QrElement(
    common,
    data: data ?? this.data,
    errorCorrection: errorCorrection ?? this.errorCorrection,
  );

  @override
  Map<String, Object?> propsJson() => {'data': data, 'ec': errorCorrection.name};
}

class RectElement extends LabelElement {
  const RectElement(super.common, {this.cornerRadius = 0});

  /// Corner radius in hmm.
  final int cornerRadius;

  @override
  ElementKind get kind => ElementKind.rect;

  @override
  RectElement rebuild(ElementCommon common) => RectElement(common, cornerRadius: cornerRadius);

  RectElement copyWith({int? cornerRadius}) =>
      RectElement(common, cornerRadius: cornerRadius ?? this.cornerRadius);

  @override
  Map<String, Object?> propsJson() => {'radius': cornerRadius};
}

class EllipseElement extends LabelElement {
  const EllipseElement(super.common);

  @override
  ElementKind get kind => ElementKind.ellipse;

  @override
  EllipseElement rebuild(ElementCommon common) => EllipseElement(common);

  @override
  Map<String, Object?> propsJson() => const {};
}

/// A straight line from the frame's top-left to its bottom-right corner.
/// A horizontal line has height 0; a vertical line has width 0.
class LineElement extends LabelElement {
  const LineElement(super.common);

  @override
  ElementKind get kind => ElementKind.line;

  @override
  LineElement rebuild(ElementCommon common) => LineElement(common);

  @override
  Map<String, Object?> propsJson() => const {};
}
