import '../merge/merge_engine.dart';
import 'package:sls_core/sls_core.dart';

/// Builds a plausible sample record for previewing a template before any
/// data is imported. Values are chosen by field name (Arabic or English) and
/// every barcode-bound field gets data valid for its symbology.
abstract final class SampleData {
  static Map<String, Object?> recordFor(LabelDocument doc) {
    final out = <String, Object?>{};
    for (final f in MergeEngine.dataFields(doc)) {
      out[f] = valueFor(f);
    }
    for (final e in doc.elements.whereType<BarcodeElement>()) {
      final f = e.binding?.field;
      if (f == null || f.startsWith(r'$')) continue;
      out[f] = switch (e.symbology) {
        BarcodeSymbology.ean13 => '6281007031233',
        BarcodeSymbology.ean8 => '96385074',
        BarcodeSymbology.upca => '036000291452',
        BarcodeSymbology.code39 => 'SKU-1001',
        BarcodeSymbology.code128 => 'SKU-1001',
        BarcodeSymbology.gs1128 => '(01)06281007031233(17)271231(10)L2401',
      };
    }
    return out;
  }

  static String valueFor(String field) {
    final f = field.toLowerCase();
    bool has(List<String> keys) => keys.any(f.contains);
    if (has(['price', 'سعر'])) return '12.50';
    if (has(['barcode', 'gtin', 'ean', 'باركود'])) return '6281007031233';
    if (has(['sku', 'code', 'كود', 'رمز'])) return 'SKU-1001';
    if (has(['expiry', 'exp', 'انتهاء'])) return '2027-06-30';
    if (has(['date', 'تاريخ', 'prod', 'انتاج', 'إنتاج'])) return '2026-12-16';
    if (has(['batch', 'lot', 'تشغيلة'])) return 'L2401';
    if (has(['qty', 'quantity', 'كمية'])) return '1';
    if (has(['unit', 'وحدة'])) return 'حبة';
    if (has(['_en', 'english'])) return 'Sample product';
    if (has(['name', 'اسم', 'title'])) return 'منتج تجريبي';
    if (has(['url', 'link', 'رابط'])) return 'https://example.com';
    return field;
  }
}
