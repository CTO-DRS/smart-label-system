import 'package:sls_assistant/sls_assistant.dart';
import 'package:sls_core/sls_core.dart';
import 'package:test/test.dart';

const entries = [
  PaletteEntry(id: 'new', titleAr: 'ملصق جديد', titleEn: 'New label', shortcut: 'Ctrl+N'),
  PaletteEntry(id: 'print-last', titleAr: 'اطبع آخر ملصق', titleEn: 'Print last label'),
  PaletteEntry(
    id: 'library',
    titleAr: 'مكتبة المنتجات',
    titleEn: 'Product library',
    kind: PaletteKind.route,
    keywords: ['/library', 'أصناف'],
  ),
  PaletteEntry(id: 'settings', titleAr: 'الإعدادات', titleEn: 'Settings', kind: PaletteKind.route),
  PaletteEntry(
    id: 'file:a',
    titleAr: 'أسعار.xlsx',
    titleEn: 'أسعار.xlsx',
    kind: PaletteKind.file,
    boost: 5,
  ),
];

List<String> q(String s) => [for (final h in PaletteSearch.search(s, entries)) h.entry.id];

LabelDocument doc(List<LabelElement> els) => LabelDocument(
  id: 'd',
  name: 'd',
  canvas: const LabelCanvas(width: 5000, height: 2500),
  elements: els,
);

ElementCommon c(String id, {String? name, String? field}) => ElementCommon(
  id: id,
  frame: const Frame(x: 0, y: 0, width: 3000, height: 800),
  name: name,
  binding: field == null ? null : DataBinding(field: field),
);

void main() {
  group('PaletteSearch', () {
    test('empty query lists everything, boosted first', () {
      expect(q('').first, 'file:a');
      expect(q('').length, entries.length);
    });
    test('Arabic prefix, hamza forms and the article are ignored', () {
      expect(q('اعدادات').first, 'settings');
      expect(q('مكتبه').first, 'library');
      expect(q('طبع اخر').first, 'print-last');
    });
    test('English and fuzzy subsequence', () {
      expect(q('prnt').first, 'print-last');
      expect(q('lib').first, 'library');
      expect(q('new lab'), ['new']);
    });
    test('keywords match (route path, synonyms) and all words are required', () {
      expect(q('/library'), contains('library'));
      expect(q('اصناف'), ['library']);
      expect(q('print zzz'), isEmpty);
    });
    test('Arabic digits are normalized', () {
      expect(PaletteSearch.norm('ملصق ٥٠'), 'ملصق 50');
    });
  });

  group('fillFromProduct', () {
    final d = doc([
      TextElement(c('t1', name: 'اسم المنتج'), text: 'x'),
      TextElement(c('t2', field: 'price'), text: '0'),
      BarcodeElement(
        c('b1', name: 'barcode'),
        symbology: BarcodeSymbology.ean13,
        data: '0',
      ),
      TextElement(c('t3'), text: 'ثابت'),
    ]);
    test('fills by element name or binding, keeps unrelated text', () {
      final out = fillFromProduct(d, {
        'name': 'أرز بسمتي',
        'price': '24.50 SAR',
        'barcode': '6281007031233',
      });
      final texts = out.elements.whereType<TextElement>().map((t) => t.text).toList();
      expect(texts, ['أرز بسمتي', '24.50 SAR', 'ثابت']);
      expect(out.elements.whereType<BarcodeElement>().single.data, '6281007031233');
      expect(out.elements[1].binding?.field, 'price');
    });
    test('an invalid code for the symbology is not written', () {
      final out = fillFromProduct(d, {'barcode': '123'});
      expect(identical(out, d), isTrue);
    });
    test('productFieldOf', () {
      expect(productFieldOf(TextElement(c('x', name: 'السعر'), text: '')), 'price');
      expect(productFieldOf(TextElement(c('x', field: 'expiry_date'), text: '')), 'expiry');
      expect(productFieldOf(TextElement(c('x'), text: '')), isNull);
    });
  });

  group('required text', () {
    final d = doc([
      TextElement(c('a'), text: '', required: true),
      TextElement(c('b', field: 'name'), text: 'sample', required: true),
      TextElement(c('c'), text: ''),
    ]);
    test('emptyRequired: static and bound', () {
      expect(emptyRequired(d).map((e) => e.id), ['a']);
      expect(emptyRequired(d, record: {'name': ' '}).map((e) => e.id), ['a', 'b']);
    });
    test('documentFacts counts empty required boxes', () {
      expect(documentFacts(d)[Facts.requiredEmpty], 1);
      expect(
        documentFacts(d, requiredFields: {'sku'}, record: {'name': 'x'})[Facts.requiredEmpty],
        2,
      );
    });
  });
}
