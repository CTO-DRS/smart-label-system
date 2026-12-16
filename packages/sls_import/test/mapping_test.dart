import 'package:sls_import/sls_import.dart';
import 'package:test/test.dart';

void main() {
  test('normalizeKey unifies Arabic forms, article and separators', () {
    expect(normalizeKey('الأسعار'), normalizeKey('اسعار'));
    expect(normalizeKey('Item-Code '), 'item_code');
    expect(normalizeKey('تاريخ  الانتهاء'), 'تاريخ_انتهاء');
  });

  test('suggest: exact, normalized, then synonyms; each column once', () {
    final m = ColumnMapper.suggest(
      ['name_ar', 'price', 'barcode', 'sku', 'expiry', 'unit'],
      ['اسم المنتج', 'السعر', 'الباركود', 'Item Code', 'تاريخ الانتهاء', 'sku'],
    );
    expect(m.columns, {
      'name_ar': 'اسم المنتج',
      'price': 'السعر',
      'barcode': 'الباركود',
      'sku': 'sku',
      'expiry': 'تاريخ الانتهاء',
    });
    expect(ColumnMapper.unmapped(['unit', 'sku'], m, ['sku']), ['unit']);
  });

  test('recordFor passes columns through and applies mapping + constants', () {
    final m = ColumnMapping(columns: {'price': 'السعر'}).withConstant('currency', 'SAR');
    final rec = m.recordFor(ImportedRow(2, {'السعر': '5', 'x': 'y'}));
    expect(rec, {'السعر': '5', 'x': 'y', 'price': '5', 'currency': 'SAR'});
    final m2 = m.withColumn('currency', 'x');
    expect(m2.constants, isEmpty);
    expect(m2.columns['currency'], 'x');
    expect(m2.withColumn('price', null).columns.containsKey('price'), isFalse);
    expect(ColumnMapping.fromJson(m.toJson()), m);
  });
}
