import 'dart:io';
import 'dart:math';

import 'package:sls_import/sls_import.dart';
import 'package:test/test.dart';

List<int> fx(String name) => File('test/fixtures/$name').readAsBytesSync();

void main() {
  test('Arabic workbook: headers, numbers, text barcodes, dates, formula without cache', () {
    final bytes = fx('products.xls');
    expect(XlsImporter.sniff(bytes), isTrue);
    expect(XlsImporter.sheetNamesOf(bytes), ['منتجات', 'Sheet2']);
    final r = XlsImporter().importSync(bytes);
    expect(r.format, ImportFormat.xls);
    expect(r.info['sheet'], 'منتجات');
    expect(r.columns, ['الاسم', 'السعر', 'الباركود', 'الكمية', 'تاريخ']);
    expect(r.rows.length, 4);
    final first = r.rows.first;
    expect(first.rowNo, 2);
    expect(first.values['الاسم'], 'حليب المراعي 1 لتر');
    expect(first.values['السعر'], '6.5');
    expect(first.values['الباركود'], '6281007000013');
    expect(first.values['الكمية'], '3');
    expect(first.values['تاريخ'], '2027-01-15');
    expect(r.rows[2].values['الباركود'], '0012345678905', reason: 'leading zeros kept');
    expect(r.rows[3].values['الكمية'], '', reason: 'formula with no cached value');
  });

  test('other sheet by name, and a missing sheet', () {
    final bytes = fx('products.xls');
    expect(XlsImporter(sheet: 'Sheet2', hasHeader: false).importSync(bytes).rows.single.values, {
      'column_1': 'x',
    });
    expect(
      () => XlsImporter(sheet: 'nope').importSync(bytes),
      throwsA(isA<ImportException>().having((e) => e.code, 'code', 'xls.sheet_missing')),
    );
  });

  test('3000 unique Arabic strings: shared strings split across CONTINUE records', () {
    final r = XlsImporter().importSync(fx('big.xls'));
    expect(r.rows.length, 3000);
    for (final i in [1, 113, 1500, 2999, 3000]) {
      expect(r.rows[i - 1].values['name'], 'منتج رقم $i — صنف تجريبي طويل الاسم');
      expect(r.rows[i - 1].values['price'], excelNumberText('${i * 1.5}'));
    }
  });

  test('RK numbers, booleans, gaps; same data stored in the mini stream', () {
    // tiny_ministream.xls holds the same BIFF stream (< 4096 bytes) in the
    // CFB mini stream, the layout Excel uses for very small workbooks.
    for (final f in ['tiny.xls', 'tiny_ministream.xls']) {
      final r = XlsImporter(hasHeader: false).importSync(fx(f));
      expect(r.rows.map((e) => e.values.values.toList()).toList(), [
        ['sku', '', ''],
        ['A-1', '', '-7'],
        ['TRUE', '', ''],
      ], reason: f);
    }
  });

  test('row limit truncates with a warning', () {
    final r = XlsImporter(limits: const ImportLimits(maxRows: 10)).importSync(fx('big.xls'));
    expect(r.rows.length, 10);
    expect(r.warnings, contains('rows.truncated:10'));
  });

  test('not an OLE2 file / xlsx renamed to xls', () {
    expect(
      () => XlsImporter().importSync(List.filled(600, 7)),
      throwsA(isA<ImportException>().having((e) => e.code, 'code', 'xls.not_ole2')),
    );
    expect(XlsImporter.sniff(fx('products_openpyxl.xlsx')), isFalse);
  });

  test('truncated or corrupted files fail with ImportException, never a crash', () {
    final good = fx('products.xls');
    final rnd = Random(42);
    for (var i = 0; i < 300; i++) {
      final b = List<int>.of(good);
      if (i.isEven) {
        b.length = 512 + rnd.nextInt(good.length - 512);
      } else {
        for (var k = 0; k < 8; k++) {
          b[512 + rnd.nextInt(good.length - 512)] = rnd.nextInt(256);
        }
      }
      try {
        XlsImporter().importSync(b);
      } on ImportException {
        // expected for most mutations
      }
    }
  });
}
