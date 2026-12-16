import 'package:sls_core/sls_core.dart';
import 'package:sls_layout/sls_layout.dart';
import 'package:test/test.dart';

String fmt(String spec, String input) => FormatPipeline.parse(spec).apply(input);

TextElement text(String id, String t, {DataBinding? b}) => TextElement(
  ElementCommon(id: id, frame: const Frame(x: 0, y: 0, width: 1000, height: 300), binding: b),
  text: t,
);

BarcodeElement bar(String id, String data, BarcodeSymbology s, {DataBinding? b}) =>
    BarcodeElement(
      ElementCommon(id: id, frame: const Frame(x: 0, y: 0, width: 3000, height: 1000), binding: b),
      symbology: s,
      data: data,
    );

LabelDocument doc(List<LabelElement> els) => LabelDocument(
  id: 'd',
  name: 'd',
  canvas: const LabelCanvas(width: 5000, height: 2500),
  elements: els,
);

final now = DateTime(2026, 12, 16, 9, 5, 7);

void main() {
  group('variable steps', () {
    test('pad / padright', () {
      expect(fmt('pad:6', '42'), '000042');
      expect(fmt('pad:4:*', '7'), '***7');
      expect(fmt('padright:4:-', 'ab'), 'ab--');
      expect(() => FormatPipeline.parse('pad:0'), throwsFormatException);
      expect(() => FormatPipeline.parse('pad:3:ab'), throwsFormatException);
    });
    test('serial with start/step and padding (BigInt exact)', () {
      expect(fmt('serial:1000', '1'), '1000');
      expect(fmt('serial:1000:5', '3'), '1010');
      expect(fmt('serial:1000:5|pad:6', '3'), '001010');
      expect(fmt('serial:99999999999999999999:1', '2'), '100000000000000000000');
      expect(fmt('serial:1', 'abc'), 'abc');
      expect(() => FormatPipeline.parse('serial'), throwsFormatException);
      expect(fmt('add:-1', '١٠'), '9');
    });
    test('checkdigit = GS1 mod 10', () {
      expect(fmt('checkdigit', '590123412345'), '5901234123457');
      expect(fmt('checkdigit', '03600029145'), '036000291452');
      expect(fmt('checkdigit', '9638507'), '96385074');
      expect(fmt('checkdigit', 'x12'), 'x12');
    });
    test('gregorian date formats incl. Arabic month names and time', () {
      expect(fmt('date:dd/MM/yyyy', '2026-12-16'), '16/12/2026');
      expect(fmt('date:d MMMM yyyy', '2026-02-05'), '5 فبراير 2026');
      expect(fmt('date:d MMMM yyyy:en', '2026-02-05'), '5 February 2026');
      expect(fmt('date:HH:mm', '2026-12-16T09:05:07'), '09:05');
      expect(fmt("date:'EXP' yy-MM", '١٦/١٢/٢٠٢٦'), 'EXP 26-12');
      expect(fmt('date:yyyy', 'not a date'), 'not a date');
      expect(fmt('date:yyyy', '2026-02-30'), '2026-02-30');
    });
    test('Hijri (Umm al-Qura)', () {
      expect(fmt('hijri:yyyy/MM/dd', '2026-02-18'), '1447/09/01');
      expect(fmt('hijri:d MMMM yyyy', '2024-06-16'), '10 ذو الحجة 1445');
      expect(fmt('hijri:yyyy', '1900-01-01'), '1900-01-01');
    });
    test('adddays for expiry dates crosses months and leap years', () {
      expect(fmt('adddays:30', '2026-12-16'), '2027-01-15');
      expect(fmt('adddays:1', '2028-02-28'), '2028-02-29');
      expect(fmt('adddays:-1|date:dd.MM.yyyy', '2026-03-01'), '28.02.2026');
    });
    test('replace / substr', () {
      expect(fmt('replace:-:', 'A-B-C'), 'ABC');
      expect(fmt('substr:0:3', 'منتجات'), 'منت');
      expect(fmt('substr:2', 'abcdef'), 'cdef');
    });
  });

  group('TemplateText', () {
    test('concatenates literals, fields and formats', () {
      final t = TemplateText.parse('{{name}} - {{price|price:2}} ر.س');
      expect(t.fields, {'name', 'price'});
      expect(t.render((f) => {'name': 'تفاح', 'price': 3.5}[f]), 'تفاح - 3.50 ر.س');
    });
    test('missing fields are reported and default applies', () {
      final missing = <String>[];
      final t = TemplateText.parse('[{{a|default:—}}][{{b}}]');
      expect(t.render((_) => null, missing: missing), '[—][]');
      expect(missing, ['a', 'b']);
    });
    test('errors', () {
      expect(() => TemplateText.parse('{{name'), throwsFormatException);
      expect(() => TemplateText.parse('{{}}'), throwsFormatException);
      expect(() => TemplateText.parse('{{a|nope}}'), throwsFormatException);
      expect(TemplateText.tryParse('plain'), isNotNull);
    });
  });

  group('MergeEngine with context', () {
    test('system fields: serial per label, today, record', () {
      final d = doc([
        text('sn', r'SN{{$seq|serial:1000:5|pad:6}}'),
        text('dt', r'{{$today|date:dd/MM/yyyy}} #{{$record}}/{{$count}}'),
        text('b', '', b: const DataBinding(field: r'$copy')),
      ]);
      final r = MergeEngine.merge(
        d,
        const {},
        context: MergeContext(recordIndex: 1, copyIndex: 2, sequence: 4, recordCount: 3, now: now),
      );
      expect(r.isClean, isTrue);
      String t(String id) => (r.document.elementById(id)! as TextElement).text;
      expect(t('sn'), 'SN001020');
      expect(t('dt'), '16/12/2026 #2/3');
      expect(t('b'), '3');
    });
    test('placeholder in barcode data with check digit is validated', () {
      final d = doc([bar('g', '{{gtin|checkdigit}}', BarcodeSymbology.ean13)]);
      final ok = MergeEngine.merge(d, {'gtin': '590123412345'}, context: MergeContext(now: now));
      expect(ok.isClean, isTrue);
      expect((ok.document.elementById('g')! as BarcodeElement).data, '5901234123457');
      final bad = MergeEngine.merge(d, {'gtin': '12'}, context: MergeContext(now: now));
      expect(bad.issues.single.code, 'barcode.length');
    });
    test('invalid template is reported, element unchanged', () {
      final d = doc([text('x', 'a {{b')]);
      final r = MergeEngine.merge(d, const {}, context: MergeContext(now: now));
      expect(r.issues.single.code, 'template.invalid');
    });
    test('referenced/data fields and per-copy detection', () {
      final d = doc([
        text('a', '{{name}} {{\$seq}}'),
        text('b', '', b: const DataBinding(field: 'price')),
      ]);
      expect(MergeEngine.referencedFields(d), {'name', r'$seq', 'price'});
      expect(MergeEngine.dataFields(d), {'name', 'price'});
      expect(MergeEngine.variesPerCopy(d), isTrue);
      expect(MergeEngine.variesPerCopy(doc([text('a', '{{name}}')])), isFalse);
    });
    test('mergeAll numbers records', () {
      final d = doc([text('a', r'{{$record}}:{{n}}')]);
      final rs = MergeEngine.mergeAll(d, [
        {'n': 'x'},
        {'n': 'y'},
      ], now: now);
      expect([for (final r in rs) (r.document.elements.single as TextElement).text], [
        '1:x',
        '2:y',
      ]);
    });
    test('validator accepts \$ fields in bindings', () {
      final d = doc([text('a', '', b: const DataBinding(field: r'$seq'))]);
      expect(validateDocument(d).where((i) => i.code.startsWith('binding')), isEmpty);
    });
  });

  test('SampleData gives valid barcode data per symbology', () {
    final d = doc([
      bar('e', '', BarcodeSymbology.ean8, b: const DataBinding(field: 'code')),
      text('n', '{{name_ar}} {{price}}'),
    ]);
    final rec = SampleData.recordFor(d);
    expect(rec['code'], '96385074');
    expect(rec['price'], '12.50');
    expect(MergeEngine.merge(d, rec, context: MergeContext(now: now)).isClean, isTrue);
  });
}
