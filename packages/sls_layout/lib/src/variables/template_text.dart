import 'package:meta/meta.dart';

import '../merge/formatters.dart';

/// One `{{field|format}}` placeholder inside a template string.
@immutable
class Placeholder {
  const Placeholder(this.field, this.format, this.pipeline);
  final String field;
  final String? format;
  final FormatPipeline pipeline;
}

/// A text with `{{field}}` / `{{field|fmt|fmt}}` placeholders, e.g.
/// `"{{name}} — {{price|price:2}} ر.س"` or `"SN{{\$seq|serial:1000|pad:6}}"`.
/// This is how values are concatenated with literals and with each other.
///
/// Literal braces: `{{{{` is not special; a lone `{{` without a closing `}}`
/// is a parse error so a typo cannot print silently.
@immutable
class TemplateText {
  TemplateText._(this.source, this._parts);

  /// Throws [FormatException] for an unclosed placeholder, an empty or
  /// invalid field name, or an unknown formatter.
  factory TemplateText.parse(String source) {
    final parts = <Object>[];
    var i = 0;
    final lit = StringBuffer();
    while (i < source.length) {
      final open = source.indexOf('{{', i);
      if (open < 0) {
        lit.write(source.substring(i));
        break;
      }
      lit.write(source.substring(i, open));
      final close = source.indexOf('}}', open + 2);
      if (close < 0) throw FormatException('unclosed {{ at $open', source);
      final inner = source.substring(open + 2, close).trim();
      final bar = inner.indexOf('|');
      final field = (bar < 0 ? inner : inner.substring(0, bar)).trim();
      if (!_field.hasMatch(field)) throw FormatException('bad field "$field"', source);
      final fmt = bar < 0 ? null : inner.substring(bar + 1).trim();
      if (lit.isNotEmpty) {
        parts.add(lit.toString());
        lit.clear();
      }
      parts.add(Placeholder(field, fmt, FormatPipeline.parse(fmt)));
      i = close + 2;
    }
    if (lit.isNotEmpty) parts.add(lit.toString());
    return TemplateText._(source, List.unmodifiable(parts));
  }

  static TemplateText? tryParse(String source) {
    try {
      return TemplateText.parse(source);
    } on FormatException {
      return null;
    }
  }

  /// Whether [s] contains a placeholder opener (cheap pre-check).
  static bool looksLikeTemplate(String s) => s.contains('{{');

  static final RegExp _field = RegExp(r'^\$?[\p{L}_][\p{L}\p{N}_.\-]{0,63}$', unicode: true);

  final String source;
  final List<Object> _parts;

  List<Placeholder> get placeholders => [..._parts.whereType<Placeholder>()];

  Set<String> get fields => {for (final p in placeholders) p.field};

  /// Renders with [lookup]; fields it returns `null` for become empty (or
  /// the step's `default:`) and are listed in [missing].
  String render(Object? Function(String field) lookup, {List<String>? missing}) {
    final b = StringBuffer();
    for (final p in _parts) {
      if (p is String) {
        b.write(p);
        continue;
      }
      final ph = p as Placeholder;
      final raw = lookup(ph.field);
      if (raw == null) missing?.add(ph.field);
      b.write(ph.pipeline.apply(raw == null ? '' : _str(raw)));
    }
    return b.toString();
  }

  static String _str(Object v) => switch (v) {
    final double d when d == d.truncateToDouble() && d.abs() < 1e15 => d.toInt().toString(),
    _ => v.toString(),
  };
}
