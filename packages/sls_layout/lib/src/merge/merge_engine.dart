import 'package:meta/meta.dart';
import 'package:sls_core/sls_core.dart';

import 'formatters.dart';

@immutable
class MergeIssue {
  const MergeIssue(this.elementId, this.code, [this.detail]);
  final String elementId;

  /// `field.missing`, `format.invalid`, or `barcode.<reason>`.
  final String code;
  final String? detail;

  @override
  String toString() => '$code@$elementId${detail == null ? '' : ' ($detail)'}';
}

class MergeResult {
  MergeResult(this.document, this.issues);
  final LabelDocument document;
  final List<MergeIssue> issues;

  /// True when every bound field was present and every barcode is valid.
  bool get isClean => issues.isEmpty;
}

/// Fills bound elements of a template document from a data record.
///
/// Only text, barcode and QR elements take bound values; the binding of any
/// other kind is ignored. Field names may use dots to reach nested maps
/// (`product.name`). The source document is never modified.
abstract final class MergeEngine {
  static MergeResult merge(LabelDocument template, Map<String, Object?> record) {
    final issues = <MergeIssue>[];
    final out = <LabelElement>[];
    for (final e in template.elements) {
      final b = e.binding;
      if (b == null || !(e is TextElement || e is BarcodeElement || e is QrElement)) {
        out.add(e);
        continue;
      }
      final pipeline = FormatPipeline.tryParse(b.format);
      if (pipeline == null) {
        issues.add(MergeIssue(e.id, 'format.invalid', b.format));
        out.add(e);
        continue;
      }
      final raw = lookupField(record, b.field);
      if (raw == null) issues.add(MergeIssue(e.id, 'field.missing', b.field));
      final value = pipeline.apply(raw == null ? '' : stringify(raw));
      out.add(switch (e) {
        TextElement() => e.copyWith(text: value),
        BarcodeElement() => () {
          final err = barcodeDataError(e.symbology, value);
          if (err != null) issues.add(MergeIssue(e.id, 'barcode.$err', value));
          return e.copyWith(data: value);
        }(),
        QrElement() => e.copyWith(data: value),
        _ => e,
      });
    }
    return MergeResult(template.copyWith(elements: out), issues);
  }

  /// Merges every record; result order matches [records].
  static List<MergeResult> mergeAll(
    LabelDocument template,
    Iterable<Map<String, Object?>> records,
  ) => [for (final r in records) merge(template, r)];

  /// All distinct field names the template binds to.
  static Set<String> boundFields(LabelDocument doc) => {
    for (final e in doc.elements) ?e.binding?.field,
  };

  static Object? lookupField(Map<String, Object?> record, String field) {
    if (record.containsKey(field)) return record[field];
    Object? cur = record;
    for (final part in field.split('.')) {
      if (cur is Map && cur.containsKey(part)) {
        cur = cur[part];
      } else {
        return null;
      }
    }
    return cur;
  }

  static String stringify(Object value) => switch (value) {
    final double d when d == d.truncateToDouble() && d.abs() < 1e15 => d.toInt().toString(),
    _ => value.toString(),
  };
}
