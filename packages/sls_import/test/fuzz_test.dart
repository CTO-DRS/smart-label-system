@Timeout(Duration(minutes: 3))
library;

import 'dart:convert';
import 'dart:math';
import 'dart:typed_data';

import 'package:archive/archive.dart';
import 'package:sls_import/sls_import.dart';
import 'package:test/test.dart';

/// Seeded fuzz/property tests: every importer either returns a table or
/// throws [ImportException] (whose code the app turns into an Arabic
/// message), never another error, and never takes long. Seeds are fixed so a
/// failure is reproducible: re-run with the printed seed.
void main() {
  const seeds = [1, 7, 42, 2026, 31337];
  final importers = <String, ImportResult Function(List<int>)>{
    'csv': (b) => CsvImporter().importSync(b),
    'json': (b) => JsonImporter().importSync(b),
    'xlsx': (b) => XlsxImporter().importSync(b),
    'xls': (b) => XlsImporter().importSync(b),
  };

  /// Runs [f]; only [ImportException] may escape, within [limit].
  void survives(String what, List<int> input, ImportResult Function(List<int>) f, {
    Duration limit = const Duration(seconds: 5),
  }) {
    final sw = Stopwatch()..start();
    try {
      final r = f(input);
      expect(r.columns.length, lessThanOrEqualTo(const ImportLimits().maxColumns), reason: what);
      for (final row in r.rows) {
        for (final v in row.values.values) {
          if (v is String) {
            expect(v.length, lessThanOrEqualTo(const ImportLimits().maxCellChars), reason: what);
          }
        }
      }
    } on ImportException catch (e) {
      expect(e.code, isNotEmpty, reason: what);
    } catch (e, st) {
      fail('$what: unexpected ${e.runtimeType}: $e\n$st');
    }
    expect(sw.elapsed, lessThan(limit), reason: '$what took ${sw.elapsed}');
  }

  Uint8List randomBytes(Random r, int n) =>
      Uint8List.fromList(List.generate(n, (_) => r.nextInt(256)));

  // Real-looking seeds to mutate.
  const csvText =
      'name_ar,price,barcode\r\n"حليب ""طازج""",5.50,6281007031233\r\nخبز,2,123\r\n';
  final csv = utf8.encode(csvText);
  final json = utf8.encode('[{"الاسم":"تمر","price":18.75},{"الاسم":"قهوة","price":"12"}]');
  final xlsx = _tinyXlsx();

  group('random bytes', () {
    for (final seed in seeds) {
      test('seed $seed', () {
        final r = Random(seed);
        for (var i = 0; i < 40; i++) {
          final b = randomBytes(r, r.nextInt(2048));
          importers.forEach((k, f) => survives('$k seed=$seed i=$i', b, f));
        }
      });
    }
  });

  group('magic headers + random tail', () {
    final heads = {
      'zip': [0x50, 0x4B, 0x03, 0x04],
      'ole2': [0xD0, 0xCF, 0x11, 0xE0, 0xA1, 0xB1, 0x1A, 0xE1],
      'utf8bom': [0xEF, 0xBB, 0xBF],
      'utf16le': [0xFF, 0xFE],
      'utf16be': [0xFE, 0xFF],
    };
    for (final seed in seeds) {
      test('seed $seed', () {
        final r = Random(seed);
        heads.forEach((name, h) {
          for (var i = 0; i < 15; i++) {
            final b = [...h, ...randomBytes(r, r.nextInt(4096))];
            importers.forEach((k, f) => survives('$k $name seed=$seed i=$i', b, f));
          }
        });
      });
    }
  });

  group('truncated and bit-flipped real files', () {
    final files = {'csv': csv, 'json': json, 'xlsx': xlsx};
    for (final seed in seeds) {
      test('seed $seed', () {
        final r = Random(seed);
        files.forEach((name, data) {
          for (var cut = 0; cut < data.length; cut += max(1, data.length ~/ 25)) {
            final b = data.sublist(0, cut);
            importers.forEach((k, f) => survives('$k $name cut=$cut', b, f));
          }
          for (var i = 0; i < 25; i++) {
            final b = Uint8List.fromList(data);
            for (var j = 0; j < 1 + r.nextInt(8); j++) {
              b[r.nextInt(b.length)] = r.nextInt(256);
            }
            importers.forEach((k, f) => survives('$k $name flip seed=$seed i=$i', b, f));
          }
        });
      });
    }
  });

  group('hostile CSV shapes', () {
    test('huge field is capped, not crashed', () {
      final b = utf8.encode('a,b\r\n${'ب' * 200000},x\r\n');
      survives('huge cell', b, importers['csv']!);
      final r = CsvImporter().importSync(b);
      expect((r.rows.first.values['a'] as String).length, const ImportLimits().maxCellChars);
    });
    test('unterminated quote over a big file ends quickly', () {
      survives('open quote', utf8.encode('a,b\n"${'x,' * 300000}'), importers['csv']!);
    });
    test('many columns and many empty lines', () {
      survives('wide', utf8.encode('${List.filled(5000, 'c').join(',')}\n1\n'), importers['csv']!);
      survives('blank', utf8.encode('a\n${'\n' * 200000}'), importers['csv']!);
    });
    test('BOMs, Windows-1256, UTF-16 and mixed RTL survive', () {
      final rtl = 'الاسم,name\r\n\u202Eحليب\u202C abc,"\u200Fمرحبا \u061C123"\r\n';
      for (final b in [
        [0xEF, 0xBB, 0xBF, ...utf8.encode(rtl)],
        [0xFF, 0xFE, ..._utf16le(rtl)],
        [0xC7, 0xE1, 0xC7, 0xD3, 0xE3, 0x2C, 0x6E, 0x0D, 0x0A, 0xCD, 0xE1, 0xED, 0xC8, 0x2C, 0x31],
        [0xEF, 0xBB, 0xBF, 0xEF, 0xBB, 0xBF, ...utf8.encode('a\n1')],
        [0xC3, 0x28, 0xA0, 0xA1, 0x2C, 0x0A, 0xE2, 0x82],
      ]) {
        survives('encoding', b, importers['csv']!);
      }
    });
    test('formula-looking cells import as plain text; library export neutralises them', () {
      final r = CsvImporter().importSync(
        utf8.encode('name,price\r\n=HYPERLINK("http://x"),1\r\n+cmd|\' /C calc\'!A0,2\r\n@SUM(1),3\r\n'),
      );
      expect(r.rows.map((e) => e.values['name']), [
        '=HYPERLINK("http://x")',
        "+cmd|' /C calc'!A0",
        '@SUM(1)',
      ]);
      final products = productsFromImport(r).products;
      final out = productsToCsv(products);
      for (final line in out.split('\r\n').skip(1).where((l) => l.isNotEmpty)) {
        expect('=+-@'.contains(line.replaceFirst('"', '')[0]), isFalse, reason: line);
      }
      final back = productsFromImport(CsvImporter().importSync(utf8.encode(out))).products;
      expect(back.map((p) => p.name), products.map((p) => p.name));
    });
  });

  group('hostile JSON shapes', () {
    test('deep nesting, huge strings, wrong types', () {
      final f = importers['json']!;
      survives('deep', utf8.encode('${'[' * 5000}${']' * 5000}'), f);
      survives('deep obj', utf8.encode('[${'{"a":' * 3000}1${'}' * 3000}]'), f);
      survives('huge', utf8.encode('[{"a":"${'ع' * 300000}"}]'), f);
      for (final s in ['null', '1', '"x"', '{}', '[1,2]', '[[1],[2]]', '[{"a":{"b":1}}]', '{"rows":5}']) {
        survives('shape $s', utf8.encode(s), f);
      }
    });
  });

  group('xlsx zip shapes', () {
    test('random zip entries and a bomb-like entry', () {
      final r = Random(5);
      for (var i = 0; i < 30; i++) {
        final a = Archive();
        for (final n in ['[Content_Types].xml', 'xl/workbook.xml', 'xl/worksheets/sheet1.xml',
            'xl/sharedStrings.xml', 'xl/_rels/workbook.xml.rels']) {
          if (r.nextBool()) a.addFile(ArchiveFile.bytes(n, randomBytes(r, r.nextInt(512))));
        }
        survives('zip $i', ZipEncoder().encodeBytes(a), importers['xlsx']!);
      }
      final bomb = Archive()
        ..addFile(ArchiveFile.bytes('xl/worksheets/sheet1.xml', Uint8List(60 * 1024 * 1024)));
      survives('bomb', ZipEncoder().encodeBytes(bomb), importers['xlsx']!,
          limit: const Duration(seconds: 20));
    });
  });
}

List<int> _utf16le(String s) => [
  for (final c in s.codeUnits) ...[c & 0xFF, c >> 8],
];

/// The smallest valid workbook the reader accepts (one sheet, inline strings).
List<int> _tinyXlsx() {
  final a = Archive();
  void add(String n, String s) => a.addFile(ArchiveFile.bytes(n, utf8.encode(s)));
  add('[Content_Types].xml',
      '<?xml version="1.0"?><Types xmlns="http://schemas.openxmlformats.org/package/2006/content-types"/>');
  add('xl/workbook.xml',
      '<?xml version="1.0"?><workbook xmlns="http://schemas.openxmlformats.org/spreadsheetml/2006/main" '
      'xmlns:r="http://schemas.openxmlformats.org/officeDocument/2006/relationships"><sheets>'
      '<sheet name="ورقة1" sheetId="1" r:id="rId1"/></sheets></workbook>');
  add('xl/_rels/workbook.xml.rels',
      '<?xml version="1.0"?><Relationships xmlns="http://schemas.openxmlformats.org/package/2006/relationships">'
      '<Relationship Id="rId1" Type="http://schemas.openxmlformats.org/officeDocument/2006/relationships/worksheet" '
      'Target="worksheets/sheet1.xml"/></Relationships>');
  add('xl/worksheets/sheet1.xml',
      '<?xml version="1.0"?><worksheet xmlns="http://schemas.openxmlformats.org/spreadsheetml/2006/main">'
      '<sheetData><row r="1"><c r="A1" t="inlineStr"><is><t>الاسم</t></is></c>'
      '<c r="B1" t="inlineStr"><is><t>price</t></is></c></row>'
      '<row r="2"><c r="A2" t="inlineStr"><is><t>حليب</t></is></c><c r="B2"><v>5.5</v></c></row>'
      '</sheetData></worksheet>');
  return ZipEncoder().encodeBytes(a);
}
