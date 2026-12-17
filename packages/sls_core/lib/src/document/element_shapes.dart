part of 'elements.dart';

// Shape elements (rectangle, ellipse, line).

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
