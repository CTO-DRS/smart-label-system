import 'package:sls_core/sls_core.dart';
import 'package:sls_layout/sls_layout.dart';
import 'package:test/test.dart';

void main() {
  test('gallery: at least 12 designs, unique ids, known categories', () {
    final designs = TemplateGallery.all.map((t) => t.id.substring(0, t.id.lastIndexOf('_'))).toSet();
    expect(designs.length, greaterThanOrEqualTo(12));
    final ids = TemplateGallery.all.map((t) => t.id).toList();
    expect(ids.toSet(), hasLength(ids.length));
    expect(ids.toSet().intersection(TemplateCatalog.all.map((t) => t.id).toSet()), isEmpty);
    final keys = TemplateGallery.categories.map((c) => c.key).toSet();
    for (final t in TemplateGallery.all) {
      expect(keys, contains(t.category.key));
    }
    expect(builtInTemplate('g_scale_58x40'), isNotNull);
    expect(builtInTemplate('price_40x30'), isNotNull);
  });

  for (final t in TemplateGallery.all) {
    test('gallery ${t.id}: valid, RTL Arabic, inside the canvas', () {
      expect(t.width, lessThanOrEqualTo(10400));
      final d = t.instantiate(id: 'x');
      final errors = validateDocument(d);
      expect(errors, isEmpty, reason: errors.join(', '));
      var rtl = 0;
      for (final e in d.elements) {
        expect(e.frame.left, greaterThanOrEqualTo(0), reason: e.id);
        expect(e.frame.right, lessThanOrEqualTo(d.canvas.width), reason: e.id);
        expect(e.frame.bottom, lessThanOrEqualTo(d.canvas.height), reason: e.id);
        final fmt = e.binding?.format;
        if (fmt != null) expect(FormatPipeline.tryParse(fmt), isNotNull, reason: fmt);
        if (e is TextElement && RegExp('[\u0600-\u06FF]').hasMatch(e.text)) {
          expect(e.style.direction, TextDir.rtl, reason: '${e.id} ${e.text}');
          rtl++;
        }
      }
      expect(rtl, greaterThan(0), reason: 'has Arabic text');
      expect(const DocumentCodec().decode(const DocumentCodec().encode(d)), d);
    });
  }

  test('search folds Arabic letters and filters by size and category', () {
    expect(TemplateGallery.search('صلاحيه').map((t) => t.category.key), contains('food'));
    expect(TemplateGallery.search('مجوهرات').every((t) => t.category.key == 'jewelry'), isTrue);
    expect(TemplateGallery.search('', size: '58×40').every((t) => t.width == 5800), isTrue);
    expect(TemplateGallery.search('58x40'), isNotEmpty);
    expect(TemplateGallery.search('', category: 'gs1'), hasLength(4));
    expect(TemplateGallery.search('لا يوجد شيء'), isEmpty);
    expect(TemplateGallery.sizes.first, '40×30');
  });

  test('GS1 gallery designs merge a GS1 string and a scale label merges', () {
    final d = TemplateGallery.byId('g_gs1_128_100x50')!.instantiate(id: 'x');
    final r = MergeEngine.merge(d, {
      'name_ar': 'تمر',
      'batch': 'B7',
      'expiry': '2027-01-31',
      'gs1': '(01)06281007031233(17)270131(10)B7',
    });
    expect(r.isClean, isTrue, reason: r.issues.join(','));
    final s = TemplateGallery.byId('g_scale_58x40')!.instantiate(id: 'y');
    final r2 = MergeEngine.merge(s, {
      'name_ar': 'لحم',
      'weight': '1.250',
      'unit_price': '39.99',
      'total': '49.99 ر.س',
      'expiry': '2026-12-25',
      'barcode': '2112345012506',
    });
    expect(r2.isClean, isTrue, reason: r2.issues.join(','));
  });

  test('gs1date and gtin14 formatters', () {
    expect(FormatPipeline.tryParse('gs1date')!.apply('2027-06-30'), '270630');
    expect(FormatPipeline.tryParse('gs1date')!.apply('30/06/2027'), '270630');
    expect(FormatPipeline.tryParse('gs1date')!.apply('270600'), '270600');
    expect(FormatPipeline.tryParse('gtin14')!.apply('6281007031233'), '06281007031233');
  });

  test('prefill fills known fields only and keeps bindings', () {
    final d = TemplateGallery.byId('g_food_58x40')!.instantiate(id: 'x');
    final out = MergeEngine.prefill(d, {'name_ar': 'لبن', 'price': '4.5'});
    final texts = out.elements.whereType<TextElement>().toList();
    expect(texts.firstWhere((e) => e.binding?.field == 'name_ar').text, 'لبن');
    expect(texts.firstWhere((e) => e.binding?.field == 'price').text, '4.50 ر.س');
    final batch = texts.firstWhere((e) => e.binding?.field == 'batch');
    expect(batch.text, 'التشغيلة: L2401');
    expect(batch.binding, isNotNull);
  });
}
