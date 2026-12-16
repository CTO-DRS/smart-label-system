import 'package:sls_integration/sls_integration.dart';
import 'package:test/test.dart';

void main() {
  final json = {
    'sku': 'R-1',
    'name_ar': 'أرز بسمتي',
    'name_en': 'Basmati rice',
    'price_minor': 1250,
    'currency': 'SAR',
    'unit': 'كيس',
    'barcodes': ['6281007031233'],
    'external_id': 'ext-9',
  };
  test('ProductDto round trip and merge record', () {
    final p = ProductDto.fromJson(json);
    expect(ProductDto.fromJson(p.toJson()).toJson(), p.toJson());
    expect(p.priceDecimal, '12.50');
    final r = p.toMergeRecord();
    expect(r['price'], '12.50');
    expect(r['barcode'], '6281007031233');
    expect(r['name_ar'], 'أرز بسمتي');
  });
  test('price decimals edge cases', () {
    ProductDto p(int minor, int d) =>
        ProductDto(sku: 's', nameAr: 'n', priceMinor: minor, currency: 'YER', currencyDecimals: d);
    expect(p(5, 2).priceDecimal, '0.05');
    expect(p(1500, 0).priceDecimal, '1500');
    expect(p(12345, 3).priceDecimal, '12.345');
  });
  test('ProductDto rejects invalid', () {
    expect(() => ProductDto.fromJson({...json, 'price_minor': -1}), throwsFormatException);
    expect(() => ProductDto.fromJson({...json, 'price_minor': 1.5}), throwsFormatException);
    expect(() => ProductDto.fromJson({...json, 'currency': 'riyal'}), throwsFormatException);
    expect(() => ProductDto.fromJson({...json, 'sku': ''}), throwsFormatException);
    expect(
      () => ProductDto.fromJson({
        ...json,
        'barcodes': [1],
      }),
      throwsFormatException,
    );
    final noName = Map<String, Object?>.of(json)..remove('name_ar');
    expect(() => ProductDto.fromJson(noName), throwsFormatException);
  });
  test('InvoiceLabelDto', () {
    final inv = InvoiceLabelDto.fromJson({
      'invoice_no': 'INV-1',
      'product': json,
      'copies': 3,
      'issued_at': '2026-12-16T10:00:00Z',
    });
    expect(inv.copies, 3);
    expect(InvoiceLabelDto.fromJson(inv.toJson()).toJson(), inv.toJson());
    expect(inv.toMergeRecord()['invoice_no'], 'INV-1');
    expect(
      () => InvoiceLabelDto.fromJson({'invoice_no': 'INV-1', 'product': json, 'copies': 0}),
      throwsFormatException,
    );
    expect(
      () => InvoiceLabelDto.fromJson({
        'invoice_no': 'INV-1',
        'product': json,
        'copies': 1,
        'issued_at': 'yesterday',
      }),
      throwsFormatException,
    );
  });
}
