import 'package:sls_import/sls_import.dart';
import 'package:test/test.dart';

void main() {
  test('import result counts valid rows and is immutable', () {
    final r = ImportResult(
      format: ImportFormat.csv,
      columns: ['sku'],
      rows: [
        ImportedRow(1, {'sku': 'a'}),
        ImportedRow(2, {'sku': ''}, errors: ['sku.empty']),
      ],
    );
    expect(r.validCount, 1);
    expect(() => r.rows.first.values['x'] = 1, throwsUnsupportedError);
  });
}
