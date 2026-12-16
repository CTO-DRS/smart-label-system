import 'package:meta/meta.dart';

/// Horizontal text alignment, logical (follows text direction).
enum TextAlignment { start, center, end }

/// Text direction. [auto] picks RTL when the first strong character is
/// Arabic/Hebrew.
enum TextDir { auto, rtl, ltr }

/// Visual style shared by all element kinds. Not every field applies to every
/// kind (e.g. font fields only to text, fill only to shapes).
///
/// Colours are 32-bit ARGB integers. Labels print monochrome, so the editor
/// defaults to black on white, but colours are kept for preview/export.
@immutable
class ElementStyle {
  const ElementStyle({
    this.strokeColor = 0xFF000000,
    this.fillColor,
    this.strokeWidth = 25,
    this.fontSizePt = 10,
    this.bold = false,
    this.italic = false,
    this.align = TextAlignment.start,
    this.direction = TextDir.auto,
    this.fontFamily,
  });

  /// Stroke / text colour (ARGB).
  final int strokeColor;

  /// Fill colour for shapes (ARGB) or `null` for no fill.
  final int? fillColor;

  /// Stroke width in hmm (25 = 0.25 mm).
  final int strokeWidth;

  /// Font size in typographic points (1 pt = 1/72 inch).
  final double fontSizePt;
  final bool bold;
  final bool italic;
  final TextAlignment align;
  final TextDir direction;

  /// Optional font family; `null` uses the app default.
  final String? fontFamily;

  static const ElementStyle defaults = ElementStyle();

  ElementStyle copyWith({
    int? strokeColor,
    int? Function()? fillColor,
    int? strokeWidth,
    double? fontSizePt,
    bool? bold,
    bool? italic,
    TextAlignment? align,
    TextDir? direction,
    String? Function()? fontFamily,
  }) => ElementStyle(
    strokeColor: strokeColor ?? this.strokeColor,
    fillColor: fillColor == null ? this.fillColor : fillColor(),
    strokeWidth: strokeWidth ?? this.strokeWidth,
    fontSizePt: fontSizePt ?? this.fontSizePt,
    bold: bold ?? this.bold,
    italic: italic ?? this.italic,
    align: align ?? this.align,
    direction: direction ?? this.direction,
    fontFamily: fontFamily == null ? this.fontFamily : fontFamily(),
  );

  Map<String, Object?> toJson() => {
    'stroke': strokeColor,
    if (fillColor != null) 'fill': fillColor,
    'strokeW': strokeWidth,
    'font': fontSizePt,
    if (bold) 'bold': true,
    if (italic) 'italic': true,
    if (align != TextAlignment.start) 'align': align.name,
    if (direction != TextDir.auto) 'dir': direction.name,
    if (fontFamily != null) 'family': fontFamily,
  };

  @override
  bool operator ==(Object other) =>
      other is ElementStyle &&
      other.strokeColor == strokeColor &&
      other.fillColor == fillColor &&
      other.strokeWidth == strokeWidth &&
      other.fontSizePt == fontSizePt &&
      other.bold == bold &&
      other.italic == italic &&
      other.align == align &&
      other.direction == direction &&
      other.fontFamily == fontFamily;

  @override
  int get hashCode => Object.hash(
    strokeColor,
    fillColor,
    strokeWidth,
    fontSizePt,
    bold,
    italic,
    align,
    direction,
    fontFamily,
  );
}

/// Binds an element's content to a field of a data record.
///
/// [format] is a formatter pipeline understood by `sls_layout`'s merge
/// engine, e.g. `"price:2"`, `"currency:SAR:2"`, `"trim|upper"`.
@immutable
class DataBinding {
  const DataBinding({required this.field, this.format});

  final String field;
  final String? format;

  Map<String, Object?> toJson() => {'field': field, if (format != null) 'format': format};

  @override
  bool operator ==(Object other) =>
      other is DataBinding && other.field == field && other.format == format;

  @override
  int get hashCode => Object.hash(field, format);
}
