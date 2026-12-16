import 'dart:convert';

import 'package:sls_import/sls_import.dart';
import 'package:test/test.dart';

void main() {
  group('CsvParser', () {
    test('quotes, escaped quotes, embedded delimiter and newline', () {
      final rows = CsvParser.parse('a,"b,1","say ""hi""","l1\nl2"\r\nx,y,z,w');
      expect(rows, [
        ['a', 'b,1', 'say "hi"', 'l1\nl2'],
        ['x', 'y', 'z', 'w'],
      ]);
    });
    test('blank lines skipped, CR only, no final newline, empty fields', () {
      expect(CsvParser.parse('a,,b\r\r\n\nc,d,'), [
        ['a', '', 'b'],
        ['c', 'd', ''],
      ]);
      expect(CsvParser.parse('""'), isEmpty, reason: 'one empty field = blank line');
    });
    test('detects ; tab | and , (ignores delimiters inside quotes)', () {
      expect(CsvParser.detectDelimiter('a;b;c\n1;"2,5";3'), ';');
      expect(CsvParser.detectDelimiter('a\tb\n1\t2'), '\t');
      expect(CsvParser.detectDelimiter('a|b|c\n1|2|3'), '|');
      expect(CsvParser.detectDelimiter('"x;y",b\n"1;2",3'), ',');
      expect(CsvParser.detectDelimiter('single'), ',');
    });
  });

  group('encoding', () {
    test('UTF-8 BOM, UTF-16LE, Windows-1256 Arabic', () {
      expect(
        decodeText([0xEF, 0xBB, 0xBF, ...utf8.encode('اسم')]).encoding,
        TextEncodingUsed.utf8Bom,
      );
      final le = [0xFF, 0xFE, 0x27, 0x06, 0x41, 0x00];
      expect(decodeText(le).text, 'اA');
      // "سعر" in cp1256 = D3 DA D1
      final d = decodeText([0xD3, 0xDA, 0xD1]);
      expect(d.encoding, TextEncodingUsed.windows1256);
      expect(d.text, 'سعر');
    });
  });

  group('CsvImporter', () {
    test('Arabic headers with BOM and semicolons', () {
      final bytes = [
        0xEF,
        0xBB,
        0xBF,
        ...utf8.encode('الاسم;السعر;الباركود\r\nتفاح;3,50;6281007031233\r\nموز;2;\r\n'),
      ];
      final r = CsvImporter().importSync(bytes);
      expect(r.columns, ['الاسم', 'السعر', 'الباركود']);
      expect(r.info, {'encoding': 'utf8Bom', 'delimiter': ';'});
      expect(r.rows.length, 2);
      expect(r.rows.first.rowNo, 2);
      expect(r.rows.first.values['السعر'], '3,50');
      expect(r.rows[1].values['الباركود'], '');
      expect(r.validCount, 2);
    });
    test('duplicate/empty headers renamed, extra cells flagged, short rows padded', () {
      final r = CsvImporter().importText('a,a,\n1,2,3\n4\n5,6,7,8');
      expect(r.columns, ['a', 'a (2)', 'column_3']);
      expect(r.warnings, containsAll(['header.duplicate:a', 'header.empty:3']));
      expect(r.rows[1].values, {'a': '4', 'a (2)': '', 'column_3': ''});
      expect(r.rows[2].valid, isFalse);
    });
    test('no header and limits', () {
      final r = CsvImporter(hasHeader: false).importText('x,y\nz,w');
      expect(r.columns, ['column_1', 'column_2']);
      expect(r.rows.length, 2);
      final big = List.generate(20, (i) => '$i').join('\n');
      final lim = CsvImporter(limits: const ImportLimits(maxRows: 5)).importText('h\n$big');
      expect(lim.rows.length, 5);
      expect(lim.warnings, contains('rows.truncated:5'));
      expect(() => CsvImporter().importText(''), throwsA(isA<ImportException>()));
    });
    test('1000 rows import quickly', () {
      final b = StringBuffer('sku,name,price\n');
      for (var i = 0; i < 1000; i++) {
        b.write('S$i,"منتج, رقم $i",${i % 50}.25\n');
      }
      final r = CsvImporter().importText(b.toString());
      expect(r.rows.length, 1000);
      expect(r.rows.last.values['name'], 'منتج, رقم 999');
    });
  });

  test('JsonImporter flattens nested objects', () {
    final r = JsonImporter().importSync(
      utf8.encode(
        jsonEncode({
          'products': [
            {
              'sku': 'A',
              'price': {'amount': 12.5, 'currency': 'SAR'},
              'tags': ['x'],
            },
            {'sku': 'B', 'name': 'ب'},
            5,
          ],
        }),
      ),
    );
    expect(r.columns, ['sku', 'price.amount', 'price.currency', 'tags', 'name']);
    expect(r.rows.first.values['price.amount'], 12.5);
    expect(r.rows.first.values['tags'], '["x"]');
    expect(r.rows[2].errors, ['row.not_object']);
    expect(
      () => JsonImporter().importSync(utf8.encode('{"a":1}')),
      throwsA(isA<ImportException>()),
    );
  });
}
