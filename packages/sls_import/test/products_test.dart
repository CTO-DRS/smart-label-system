import 'dart:convert';

import 'package:sls_import/sls_import.dart';
import 'package:test/test.dart';

void main() {
  group('price', () {
    test('parsePriceMinor accepts Arabic digits and separators', () {
      expect(parsePriceMinor('12.5'), 1250);
      expect(parsePriceMinor('١٢٫٥٠'), 1250);
      expect(parsePriceMinor('12,50'), 1250);
      expect(parsePriceMinor('1,250.00'), 125000);
      expect(parsePriceMinor('24.50 ر.س'), 2450);
      expect(parsePriceMinor('abc'), isNull);
      expect(formatMinor(5), '0.05');
    });
  });

  group('ProductRecord', () {
    test('validate', () {
      expect(const ProductRecord(name: 'أرز', barcode: '6281007031233').validate(), isEmpty);
      expect(const ProductRecord(name: ' ').validate(), {'name': 'required'});
      expect(const ProductRecord(name: 'x', barcode: '6281007031234').validate(), {
        'barcode': 'checkDigit',
      });
      expect(const ProductRecord(name: 'x', currency: 'sr').validate(), {'currency': 'currency'});
      expect(const ProductRecord(name: 'x', expiryDays: -1).validate(), {'expiry': 'expiry'});
      expect(barcodeError('ABC-12'), isNull);
      expect(barcodeError('رمز'), 'digits');
    });
    test('fields with expiry from today', () {
      const p = ProductRecord(name: 'حليب', priceMinor: 650, expiryDays: 7, barcode: '12345670');
      expect(p.fields(today: DateTime(2026, 12, 30)), {
        'name': 'حليب',
        'price': '6.50 SAR',
        'barcode': '12345670',
        'expiry': '2027-01-06',
      });
    });
  });

  group('table mapping', () {
    test('Arabic headers map onto products; bad rows are reported', () {
      final r = CsvImporter().importText(
        'اسم المنتج,السعر,الباركود,الوحدة,مدة الصلاحية\n'
        'أرز,24.50,6281007031233,كيس,365\n'
        ',5,,,\n'
        'سكر,٧٫٢٥,,كيلو,\n',
      );
      final out = productsFromImport(r);
      expect(out.products.map((p) => (p.name, p.priceMinor, p.expiryDays)), [
        ('أرز', 2450, 365),
        ('سكر', 725, null),
      ]);
      expect(out.products.first.unit, 'كيس');
      expect(out.rejected.keys, [3]);
      expect(out.rejected[3], ['name.required']);
    });
    test('CSV export round-trips through the importer', () {
      const ps = [
        ProductRecord(name: 'قهوة, عربية', sku: 'C1', priceMinor: 3500, notes: 'سطر "مهم"'),
        ProductRecord(name: 'Tea', barcode: '12345670', priceMinor: 900, expiryDays: 30),
      ];
      final csv = productsToCsv(ps);
      expect(csv.startsWith('\uFEFFname,sku,barcode'), isTrue);
      final back = productsFromImport(CsvImporter().importSync(utf8.encode(csv)));
      expect(back.rejected, isEmpty);
      expect(back.products, ps);
    });
  });
}
