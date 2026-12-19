import 'package:sls_core/sls_core.dart';
import 'package:sls_layout/sls_layout.dart';
import 'package:test/test.dart';

ElementCommon c(String id, String field, [String? format]) => ElementCommon(
  id: id,
  frame: const Frame(x: 0, y: 0, width: 100, height: 100),
  binding: DataBinding(field: field, format: format),
);

void main() {
  group('formatDecimal', () {
    test('exact half-up rounding', () {
      expect(formatDecimal('1.005', 2), '1.01');
      expect(formatDecimal('2.675', 2), '2.68');
      expect(formatDecimal('12', 2), '12.00');
      expect(formatDecimal('-0.004', 2), '0.00');
      expect(formatDecimal('-1.5', 0), '-2');
      expect(formatDecimal('١٢٫٥', 2), '12.50');
      expect(formatDecimal('12,5', 1), '12.5');
      expect(formatDecimal('abc', 2), isNull);
      expect(formatDecimal('1e5', 2), isNull);
    });
    test('minor units', () {
      expect(minorToDecimal('1250', 2), '12.50');
      expect(minorToDecimal('5', 2), '0.05');
      expect(minorToDecimal('-5', 2), '-0.05');
      expect(minorToDecimal('100', 0), '100');
      expect(minorToDecimal('1.5', 2), isNull);
    });
  });
  group('FormatPipeline', () {
    test('chains steps', () {
      expect(FormatPipeline.parse(' trim | upper ').apply('  abc '), 'ABC');
      expect(FormatPipeline.parse('title').apply('hello WORLD'), 'Hello World');
      expect(FormatPipeline.parse('price:2').apply('3.456'), '3.46');
      expect(FormatPipeline.parse('minor:2|currency:SAR:2:ar').apply('1250'), '12.50 ر.س');
      expect(FormatPipeline.parse('currency:USD').apply('3'), '3.00 USD');
      expect(FormatPipeline.parse('prefix:SKU-').apply('12'), 'SKU-12');
      expect(FormatPipeline.parse('prefix:x').apply(''), '');
      // Spaces inside text arguments are kept, also at the end of the spec.
      expect(
        FormatPipeline.parse('gtin14|prefix:GTIN ').apply('6281007031233'),
        'GTIN 06281007031233',
      );
      expect(FormatPipeline.parse('prefix:الوزن: |suffix: كجم').apply('1.250'), 'الوزن: 1.250 كجم');
      expect(FormatPipeline.parse(' maxlen: 3 ').apply('abcdef'), 'abc');
      expect(FormatPipeline.parse('suffix: كجم').apply('2'), '2 كجم');
      expect(FormatPipeline.parse('maxlen:3').apply('abcdef'), 'abc');
      expect(FormatPipeline.parse('price:2|digits:arabic').apply('12.5'), '١٢٫٥٠');
      expect(FormatPipeline.parse('digits:latin').apply('١٢٣'), '123');
      expect(FormatPipeline.parse('default:غير متوفر|upper').apply(''), 'غير متوفر');
      expect(FormatPipeline.parse(null).apply('x'), 'x');
      expect(FormatPipeline.parse('price').apply('not a number'), 'not a number');
    });
    test('rejects bad specs', () {
      expect(() => FormatPipeline.parse('explode'), throwsFormatException);
      expect(() => FormatPipeline.parse('price:99'), throwsFormatException);
      expect(() => FormatPipeline.parse('currency:sar'), throwsFormatException);
      expect(() => FormatPipeline.parse('maxlen'), throwsFormatException);
      expect(() => FormatPipeline.parse('digits:roman'), throwsFormatException);
      expect(FormatPipeline.tryParse('explode'), isNull);
    });
  });
  group('MergeEngine', () {
    final template = LabelDocument(
      id: 't',
      name: 'tpl',
      canvas: const LabelCanvas(width: 5000, height: 2500),
      elements: [
        TextElement(c('name', 'name_ar'), text: 'اسم'),
        TextElement(c('price', 'price', 'currency:SAR:2:ar'), text: '0'),
        BarcodeElement(c('bc', 'barcode'), symbology: BarcodeSymbology.ean13, data: ''),
        QrElement(c('qr', 'meta.url'), data: ''),
        RectElement(c('box', 'ignored')),
        const TextElement(
          ElementCommon(id: 'static', frame: Frame(x: 0, y: 0, width: 1, height: 1)),
          text: 'ثابت',
        ),
      ],
    );
    test('fills bound elements, leaves template untouched', () {
      final r = MergeEngine.merge(template, {
        'name_ar': 'حليب',
        'price': 7.5,
        'barcode': '6281007031233',
        'meta': {'url': 'https://x.y/1'},
      });
      expect(r.isClean, isTrue, reason: r.issues.toString());
      String text(String id) => (r.document.elementById(id)! as TextElement).text;
      expect(text('name'), 'حليب');
      expect(text('price'), '7.50 ر.س');
      expect(text('static'), 'ثابت');
      expect((r.document.elementById('bc')! as BarcodeElement).data, '6281007031233');
      expect((r.document.elementById('qr')! as QrElement).data, 'https://x.y/1');
      expect((template.elementById('name')! as TextElement).text, 'اسم');
    });
    test('reports missing fields and invalid barcodes', () {
      final r = MergeEngine.merge(template, {'barcode': '123'});
      final codes = r.issues.map((i) => i.code).toSet();
      expect(codes, containsAll(['field.missing', 'barcode.length']));
      expect(r.isClean, isFalse);
    });
    test('reports invalid format', () {
      final bad = template.copyWith(elements: [TextElement(c('x', 'a', 'explode'), text: '')]);
      expect(MergeEngine.merge(bad, {'a': '1'}).issues.single.code, 'format.invalid');
    });
    test('mergeAll and boundFields', () {
      final rs = MergeEngine.mergeAll(template, List.generate(1000, (i) => {'name_ar': 'p$i'}));
      expect(rs, hasLength(1000));
      expect((rs[999].document.elementById('name')! as TextElement).text, 'p999');
      expect(
        MergeEngine.boundFields(template),
        containsAll(['name_ar', 'price', 'barcode', 'meta.url']),
      );
    });
    test('integral doubles print without .0', () {
      expect(MergeEngine.stringify(5.0), '5');
      expect(MergeEngine.stringify(5.25), '5.25');
    });
  });
}
