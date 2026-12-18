import 'package:sls_core/sls_core.dart';

import '../arabic_normalizer.dart';

/// Product field keys used when filling a design from a product.
abstract final class ProductFields {
  static const name = 'name';
  static const price = 'price';
  static const barcode = 'barcode';
  static const sku = 'sku';
  static const unit = 'unit';
  static const expiry = 'expiry';
  static const notes = 'notes';

  /// Bracketed GS1 element string for GS1-128 / GS1 DataMatrix (0.5.0).
  static const gs1 = 'gs1';
  static const batch = 'batch';
}

/// Words that point an element at a product field (element name or binding
/// field, Arabic or English, normalized).
const _aliases = <String, List<String>>{
  ProductFields.name: ['name', 'name_ar', 'product', 'title', 'item', 'اسم', 'منتج', 'صنف'],
  ProductFields.price: ['price', 'سعر'],
  ProductFields.barcode: ['barcode', 'ean', 'gtin', 'باركود'],
  ProductFields.sku: ['sku', 'code', 'كود', 'رمز'],
  ProductFields.unit: ['unit', 'وحده'],
  ProductFields.expiry: ['expiry', 'exp', 'date', 'انتهاء', 'صلاحيه', 'تاريخ'],
  ProductFields.notes: ['notes', 'note', 'extra', 'ملاحظات'],
  ProductFields.gs1: ['gs1'],
  ProductFields.batch: ['batch', 'lot', 'تشغيله'],
};

/// The product field an element stands for, from its binding field or its
/// name (`null` when neither says).
String? productFieldOf(LabelElement e) {
  for (final raw in [e.binding?.field, e.name]) {
    if (raw == null) continue;
    final n = ArabicNormalizer.normalize(raw).toLowerCase().replaceAll(RegExp(r'[\s\-]+'), '_');
    final k = n.startsWith('ال') && n.length > 3 ? n.substring(2) : n;
    for (final a in _aliases.entries) {
      if (a.value.any((v) => k == v || k.startsWith('${v}_'))) return a.key;
    }
  }
  return null;
}

/// Fills a design from a product: text elements and codes whose binding or
/// name matches a field get the product's value (bindings stay, so batch
/// printing still works). Bar codes take the product code only when it is
/// valid for the element's symbology. Returns the same document when
/// nothing matched.
LabelDocument fillFromProduct(LabelDocument doc, Map<String, String> values) {
  var changed = false;
  final out = <LabelElement>[];
  for (final e in doc.elements) {
    final f = productFieldOf(e);
    final v = f == null ? null : values[f];
    if (v == null || v.isEmpty) {
      out.add(e);
      continue;
    }
    switch (e) {
      case final TextElement t when t.text != v:
        out.add(t.copyWith(text: v));
        changed = true;
      case final BarcodeElement b when b.data != v && barcodeDataError(b.symbology, v) == null:
        out.add(b.copyWith(data: v));
        changed = true;
      case final QrElement q when q.data != v:
        out.add(q.copyWith(data: v));
        changed = true;
      default:
        out.add(e);
    }
  }
  return changed ? doc.copyWith(elements: out) : doc;
}

/// Required text elements that are empty, given an optional data record
/// (a bound element takes its value from the record when one is given).
List<TextElement> emptyRequired(LabelDocument doc, {Map<String, Object?> record = const {}}) => [
  for (final t in doc.elements.whereType<TextElement>())
    if (t.required && _valueOf(t, record).trim().isEmpty) t,
];

String _valueOf(TextElement t, Map<String, Object?> record) {
  final f = t.binding?.field;
  if (f != null && record.isNotEmpty) return '${record[f] ?? ''}';
  return t.text;
}
