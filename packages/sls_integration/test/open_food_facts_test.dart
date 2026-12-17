import 'package:sls_integration/sls_integration.dart';
import 'package:test/test.dart';

void main() {
  test('productUri only for GTIN-like codes', () {
    expect(
      OpenFoodFacts.productUri('3274080005003').toString(),
      startsWith('https://world.openfoodfacts.org/api/v3/product/3274080005003?fields='),
    );
    expect(OpenFoodFacts.productUri('ABC'), isNull);
    expect(OpenFoodFacts.productUri('123'), isNull);
  });
  test('parse v3 and v2 answers', () {
    final p = OpenFoodFacts.parse({
      'code': '3274080005003',
      'status': 'success',
      'product': {'product_name': 'Eau de source', 'brands': 'Cristaline, X', 'quantity': '1.5 L'},
    })!;
    expect((p.code, p.name, p.brand), ('3274080005003', 'Eau de source', 'Cristaline'));
    expect(p.displayName, 'Eau de source Cristaline 1.5 L');
    final ar = OpenFoodFacts.parse({
      'status': 1,
      'product': {'product_name_ar': 'ماء', 'product_name': 'Water'},
    });
    expect(ar!.name, 'ماء');
  });
  test('not found or nameless is null', () {
    expect(OpenFoodFacts.parse({'status': 'failure', 'product': null}), isNull);
    expect(OpenFoodFacts.parse({'status': 0}), isNull);
    expect(
      OpenFoodFacts.parse({
        'status': 'success',
        'product': {'brands': 'x'},
      }),
      isNull,
    );
  });
}
