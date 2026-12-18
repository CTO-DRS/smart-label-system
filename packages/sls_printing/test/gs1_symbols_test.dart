import 'dart:convert';

import 'package:sls_core/sls_core.dart';
import 'package:sls_printing/sls_printing.dart';
import 'package:test/test.dart';

import 'helpers.dart';

/// Reads Code 128 runs back to codewords (inverse of Gs1128.runs).
List<int> decodeRuns(List<int> runs) {
  final out = <int>[];
  var i = 0;
  while (i < runs.length) {
    final n = runs.length - i == 7 ? 7 : 6;
    out.add(Gs1128.patterns.indexOf(runs.sublist(i, i + n).join()));
    i += n;
  }
  return out;
}

// The 16×16 GS1 DataMatrix for (01)09501101530003; this exact matrix was
// decoded by zxing-cpp 2.x as ]d2 "0109501101530003" (work/gs1_verify).
const dm0 = [
  '#.#.#.#.#.#.#.#.',
  '##..####.##...##',
  '#...#.#...##....',
  '#.##..##.#..#..#',
  '###.#.#.#.#.....',
  '#....##.########',
  '#..#####.##..#..',
  '##.#..####.....#',
  '###...#.#...###.',
  '##...#####.#.###',
  '#......##...###.',
  '##.#####.#..#.##',
  '##.......####...',
  '#.##.#.##....#.#',
  '#.#.#..##.....#.',
  '################',
];

void main() {
  group('GS1-128', () {
    test('codewords: Start C, FNC1, digit pairs, mod 103 check, stop', () {
      final cws = Gs1128.codewords('(01)09501101530003');
      // 105 + 1·102 + 2·1 + 3·9 + 4·50 + 5·11 + 6·1 + 7·53 + 8·0 + 9·3 = 895 → 71.
      expect(cws, [105, 102, 1, 9, 50, 11, 1, 53, 0, 3, 71, 106]);
      expect(decodeRuns(Gs1128.runs(cws)), cws);
      expect(Gs1128.patterns[102], '411131'); // FNC1
      expect(Gs1128.patterns[106], '2331112'); // stop
    });

    test('switches to B for text and FNC1 after variable-length AIs', () {
      final cws = Gs1128.codewords('(10)A1(21)7');
      expect(cws.sublist(0, 8), [
        105,
        102,
        10,
        100,
        'A'.codeUnitAt(0) - 32,
        '1'.codeUnitAt(0) - 32,
        102,
        18,
      ]);
    });

    test('encodeLinear: bracketed text, same runs, invalid data refused', () {
      final s = encodeLinear(BarcodeSymbology.gs1128, '(01)09501101530003(17)271231(10)AB12');
      expect(s.text, '(01)09501101530003(17)271231(10)AB12');
      expect(decodeRuns(s.runs), s.codewords);
      expect(
        () => encodeLinear(BarcodeSymbology.gs1128, '(01)09501101530004'),
        throwsA(isA<SymbolEncodingException>()),
      );
      expect(
        () => Gs1128.codewords('(10)${'A' * 20}(21)${'B' * 20}(17)271231'),
        throwsA(isA<Gs1Exception>().having((e) => e.code, 'code', 'too_long')),
      );
    });

    test('ZPL and TSPL data come from the same codewords', () {
      final cws = Gs1128.codewords('(01)09501101530003(17)271231(10)AB-12');
      expect(Gs1128.zplData(cws), '>;>801095011015300031727123110>6AB-12');
      expect(Gs1128.tsplData(cws), '!105!10201095011015300031727123110!100AB-12');
      // Zebra's own example: GTIN + serial.
      expect(
        Gs1128.zplData(Gs1128.codewords('(01)12345678901231(21)123456')),
        '>;>8011234567890123121123456',
      );
      expect(Gs1128.zplData(Gs1128.codewords('(10)A>B')), isNull);
      expect(Gs1128.tsplData(Gs1128.codewords('(10)A!B')), isNull);
    });
  });

  group('GS1 DataMatrix', () {
    test('matrix matches the scanner-verified symbol', () {
      final m = encodeGs1DataMatrix('(01)09501101530003');
      expect(m.size, 16);
      final rows = [
        for (var y = 0; y < 16; y++)
          [for (var x = 0; x < 16; x++) m.isDark(x, y) ? '#' : '.'].join(),
      ];
      expect(rows, dm0);
    });

    test('encodeMatrix picks QR or DataMatrix; bad GS1 data throws', () {
      const common = ElementCommon(id: 'q', frame: Frame(x: 0, y: 0, width: 1000, height: 1000));
      expect(encodeMatrix(const QrElement(common, data: 'x')).size, 21);
      expect(
        encodeMatrix(
          const QrElement(
            common,
            data: '(01)09501101530003',
            symbology: MatrixSymbology.gs1DataMatrix,
          ),
        ).size,
        16,
      );
      expect(() => encodeGs1DataMatrix('(17)271399'), throwsA(isA<SymbolEncodingException>()));
    });
  });

  group('native GS1 per language', () {
    final els = [
      BarcodeElement(
        c('b', 200, 200, 4600, 1000),
        symbology: BarcodeSymbology.gs1128,
        data: '(01)09501101530003(10)AB12',
        showText: false,
      ),
      QrElement(
        c('m', 200, 1400, 1000, 1000),
        data: '(01)09501101530003(21)S_1',
        symbology: MatrixSymbology.gs1DataMatrix,
      ),
    ];
    final d = docOf(els, h: 2600);
    Future<PrintPlan> plan(PrinterLanguage l) =>
        PrintPlanner(printer: printerFor(l), profile: media(h: 2600)).plan(d, BoxRasterizer());

    test('ZPL: ^BC with >;>8 and ^BX quality 200 with _1', () async {
      final p = await plan(PrinterLanguage.zpl);
      expect(p.items.whereType<NativeBarcode>(), hasLength(1));
      expect(p.items.whereType<NativeMatrix>(), hasLength(1));
      final zpl = latin1.decode(const ZplEncoder().encode([p], media(h: 2600)));
      expect(zpl, contains('^BCN,'));
      expect(zpl, contains('^FD>;>8010950110153000310>6AB12^FS'));
      expect(zpl, matches(RegExp(r'\^BXN,\d+,200,\d+,\d+,,_\^FD_1010950110153000321S__1\^FS')));
    });

    test('TSPL: 128M with !102 and DMATRIX with ~1', () async {
      final p = await plan(PrinterLanguage.tspl);
      final t = latin1.decode(const TsplEncoder().encode([p], media(h: 2600)));
      expect(t, contains('"128M"'));
      expect(t, contains('"!105!102010950110153000310!100AB12"'));
      expect(
        t,
        matches(RegExp(r'DMATRIX \d+,\d+,\d+,\d+,c126,x\d+,\d+,\d+,"~1010950110153000321S_1"')),
      );
    });

    test('EPL2 has no verified GS1 command: both are bitmaps', () async {
      final p = await plan(PrinterLanguage.epl2);
      expect(p.items.whereType<NativeBarcode>(), isEmpty);
      expect(p.items.whereType<NativeMatrix>(), isEmpty);
      expect(p.decisions.map((x) => x.reason), containsAll(['not_native_epl2']));
    });

    test('GS1-128 with its text line stays a bitmap everywhere', () {
      final e = BarcodeElement(
        c('b', 200, 200, 4600, 1000),
        symbology: BarcodeSymbology.gs1128,
        data: '(01)09501101530003',
      );
      final r = PrintPlanner(
        printer: printerFor(PrinterLanguage.zpl),
        profile: media(),
      ).decide(docOf([e]));
      expect(r.single.reason, 'gs1_text_bitmap');
    });
  });
}
