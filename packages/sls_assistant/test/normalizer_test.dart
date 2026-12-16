import 'package:sls_assistant/sls_assistant.dart';
import 'package:test/test.dart';

void main() {
  test('normalizes arabic variants', () {
    expect(ArabicNormalizer.normalize('أَسْعَارُ  الـمنتجات'), 'اسعار المنتجات');
    expect(ArabicNormalizer.normalize('إطبع ١٠٠ ملصق'), 'اطبع 100 ملصق');
    expect(ArabicNormalizer.normalize('مكتبة على'), 'مكتبه علي');
    expect(ArabicNormalizer.normalize('  ۴۰  '), '40');
  });
}
