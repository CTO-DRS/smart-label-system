import 'package:meta/meta.dart';
import 'package:sls_core/sls_core.dart';

import '../variables/merge_context.dart';
import '../variables/template_text.dart';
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
/// Only text, barcode and QR elements take values. An element is filled
/// either from its `binding` (one field + format pipeline) or, when it has no
/// binding, from `{{field|format}}` placeholders in its text/data (see
/// [TemplateText]). Field names may use dots to reach nested maps
/// (`product.name`); `$`-fields come from the [MergeContext]. The source
/// document is never modified.
abstract final class MergeEngine {
  static MergeResult merge(
    LabelDocument template,
    Map<String, Object?> record, {
    MergeContext? context,
  }) {
    final ctx = context ?? MergeContext(now: DateTime.now());
    final system = ctx.systemFields;
    Object? lookup(String f) =>
        MergeContext.isSystemField(f) ? system[f] : lookupField(record, f);
    final issues = <MergeIssue>[];
    final out = <LabelElement>[];
    for (final e in template.elements) {
      if (!(e is TextElement || e is BarcodeElement || e is QrElement)) {
        out.add(e);
        continue;
      }
      final b = e.binding;
      final String value;
      if (b != null) {
        final pipeline = FormatPipeline.tryParse(b.format);
        if (pipeline == null) {
          issues.add(MergeIssue(e.id, 'format.invalid', b.format));
          out.add(e);
          continue;
        }
        final raw = lookup(b.field);
        if (raw == null) issues.add(MergeIssue(e.id, 'field.missing', b.field));
        value = pipeline.apply(raw == null ? '' : stringify(raw));
      } else {
        final src = contentOf(e);
        if (!TemplateText.looksLikeTemplate(src)) {
          out.add(e);
          continue;
        }
        final t = TemplateText.tryParse(src);
        if (t == null) {
          issues.add(MergeIssue(e.id, 'template.invalid', src));
          out.add(e);
          continue;
        }
        final missing = <String>[];
        value = t.render(lookup, missing: missing);
        for (final m in missing) {
          issues.add(MergeIssue(e.id, 'field.missing', m));
        }
      }
      out.add(switch (e) {
        TextElement() => e.copyWith(text: value),
        BarcodeElement() => () {
          final err = barcodeDataError(e.symbology, value);
          if (err != null) issues.add(MergeIssue(e.id, 'barcode.$err', value));
          return e.copyWith(data: value);
        }(),
        QrElement() => () {
          if (value.isEmpty) issues.add(MergeIssue(e.id, 'qr.empty'));
          return e.copyWith(data: value);
        }(),
        _ => e,
      });
    }
    return MergeResult(template.copyWith(elements: out), issues);
  }

  /// Merges every record; result order matches [records]. Record i gets
  /// `$record` = i + 1 and `$seq` = i + 1 (one copy each).
  static List<MergeResult> mergeAll(
    LabelDocument template,
    Iterable<Map<String, Object?>> records, {
    DateTime? now,
  }) {
    final list = records.toList();
    final t = now ?? DateTime.now();
    return [
      for (var i = 0; i < list.length; i++)
        merge(
          template,
          list[i],
          context: MergeContext(recordIndex: i, sequence: i, recordCount: list.length, now: t),
        ),
    ];
  }

  /// Fills only the elements whose bound field is in [record] (or is a
  /// system field); every other element keeps its sample content. Bindings
  /// stay, so the result still works as a batch template. Used to print a
  /// built-in template for one product (0.5.0).
  static LabelDocument prefill(
    LabelDocument template,
    Map<String, Object?> record, {
    MergeContext? context,
  }) {
    final merged = merge(template, record, context: context).document;
    final byId = {for (final e in merged.elements) e.id: e};
    return template.copyWith(
      elements: [
        for (final e in template.elements)
          switch (e.binding?.field) {
            final String f when MergeContext.isSystemField(f) || lookupField(record, f) != null =>
              byId[e.id]!,
            _ => e,
          },
      ],
    );
  }

  /// The text/data a variable element carries in the template.
  static String contentOf(LabelElement e) => switch (e) {
    TextElement() => e.text,
    BarcodeElement() => e.data,
    QrElement() => e.data,
    _ => '',
  };

  /// Field names the template binds to (bindings only, as in Phase 1).
  static Set<String> boundFields(LabelDocument doc) => {
    for (final e in doc.elements) ?e.binding?.field,
  };

  /// Every field the template reads: bindings plus `{{…}}` placeholders,
  /// including `$`-system fields.
  static Set<String> referencedFields(LabelDocument doc) {
    final out = <String>{};
    for (final e in doc.elements) {
      if (!(e is TextElement || e is BarcodeElement || e is QrElement)) continue;
      final b = e.binding;
      if (b != null) {
        out.add(b.field);
      } else {
        final t = TemplateText.tryParse(contentOf(e));
        if (t != null) out.addAll(t.fields);
      }
    }
    return out;
  }

  /// Data-source fields the template needs (system fields excluded).
  static Set<String> dataFields(LabelDocument doc) =>
      referencedFields(doc).where((f) => !MergeContext.isSystemField(f)).toSet();

  /// True when copies of one record can differ (`$copy`, `$seq`, `$now`),
  /// so each copy must be merged and sent as its own label.
  static bool variesPerCopy(LabelDocument doc) => referencedFields(
    doc,
  ).any((f) => f == r'$copy' || f == r'$seq' || f == r'$now');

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
