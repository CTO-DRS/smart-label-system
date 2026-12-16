import 'package:sls_core/sls_core.dart';
import 'package:sls_layout/sls_layout.dart';
import 'package:test/test.dart';

void main() {
  test('catalog covers all categories and required sizes', () {
    final keys = TemplateCatalog.all.map((t) => t.category.key).toSet();
    expect(keys, {'product', 'price', 'inventory', 'barcode', 'shipping', 'shelf'});
    final sizes = TemplateCatalog.all.map((t) => '${t.width ~/ 100}x${t.height ~/ 100}').toSet();
    expect(sizes, containsAll(['50x25', '40x30', '58x40', '100x50', '100x150']));
  });
  test('ids unique', () {
    final ids = TemplateCatalog.all.map((t) => t.id).toList();
    expect(ids.toSet(), hasLength(ids.length));
    expect(TemplateCatalog.byId('price_40x30'), isNotNull);
    expect(TemplateCatalog.byId('nope'), isNull);
    expect(TemplateCatalog.inCategory('shipping'), hasLength(2));
  });
  for (final t in TemplateCatalog.all) {
    test('template ${t.id} is valid, <=104mm wide, elements inside canvas', () {
      expect(t.width, lessThanOrEqualTo(10400));
      final d = t.instantiate(id: 'x');
      final errors = validateDocument(d);
      expect(errors, isEmpty, reason: errors.join(', '));
      for (final e in d.elements) {
        expect(e.frame.left, greaterThanOrEqualTo(0), reason: e.id);
        expect(e.frame.top, greaterThanOrEqualTo(0), reason: e.id);
        expect(e.frame.right, lessThanOrEqualTo(d.canvas.width), reason: e.id);
        expect(e.frame.bottom, lessThanOrEqualTo(d.canvas.height), reason: e.id);
        final fmt = e.binding?.format;
        if (fmt != null) {
          expect(FormatPipeline.tryParse(fmt), isNotNull, reason: fmt);
        }
      }
      expect(d.meta['templateId'], t.id);
      expect(const DocumentCodec().decode(const DocumentCodec().encode(d)), d);
    });
  }
  test('template merges with a product record', () {
    final d = TemplateCatalog.byId('product_50x25')!.instantiate(id: 'x');
    final r = MergeEngine.merge(d, {
      'name_ar': 'أرز',
      'name_en': 'Rice',
      'price': '12.5',
      'sku': 'R1',
      'barcode': '6281007031233',
    });
    expect(r.isClean, isTrue, reason: r.issues.join(','));
  });
}
