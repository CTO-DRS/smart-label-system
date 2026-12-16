import 'dart:convert';
import 'dart:typed_data';

import 'package:sls_printing/sls_printing.dart';
import 'package:test/test.dart';

String text(Uint8List b) => latin1.decode(b);

void main() {
  group('Epl2Builder golden output (EPL Programming Guide 14245L-003)', () {
    test('setup commands, LF-only line ends', () {
      final b = Epl2Builder()
        ..lineFeed()
        ..labelWidth(406)
        ..formLength(203, const Epl2Gap(24))
        ..speed(3)
        ..density(10)
        ..printDirection(fromTop: true)
        ..clearImageBuffer();
      expect(text(b.takeBytes()), '\nq406\nQ203,24\nS3\nD10\nZT\nN\n');
    });

    test('Q black mark and continuous (p.139)', () {
      final b = Epl2Builder()
        ..formLength(100, const Epl2BlackMark(24, 24))
        ..formLength(800, const Epl2Continuous());
      expect(text(b.takeBytes()), 'Q100,B24+24\nQ800,0\n');
    });

    test('A text matches the guide example form (p.45)', () {
      final b = Epl2Builder()
        ..text(50, 0, 'Example 1', font: Epl2Font.f1)
        ..text(50, 300, 'Example 6', hMul: 2, vMul: 2, reverse: true);
      expect(text(b.takeBytes()), 'A50,0,0,1,1,1,N,"Example 1"\nA50,300,0,3,2,2,R,"Example 6"\n');
    });

    test('A escapes quote and backslash, strips CR/LF (pp.22-23)', () {
      final b = Epl2Builder()..text(0, 0, 'a"b\\c\r\nP9');
      expect(text(b.takeBytes()), 'A0,0,0,3,1,1,N,"a\\"b\\\\cP9"\n');
    });

    test('A rejects non-ASCII (Arabic) instead of mis-printing', () {
      expect(() => Epl2Builder().text(0, 0, 'سعر'), throwsA(isA<PrinterEncodingException>()));
    });

    test('B bar code matches the guide example form (p.54)', () {
      final b = Epl2Builder()
        ..barcode(10, 10, Epl2Barcode.code39, '998152-001', narrow: 3, wide: 7, height: 200);
      expect(text(b.takeBytes()), 'B10,10,0,3,3,7,200,B,"998152-001"\n');
    });

    test('B types and ranges from Table 1 (p.53)', () {
      final b = Epl2Builder()
        ..barcode(0, 0, Epl2Barcode.ean13, '590123412345', narrow: 2, wide: 4, height: 60)
        ..barcode(
          0,
          0,
          Epl2Barcode.ean8,
          '9638507',
          narrow: 2,
          wide: 4,
          height: 60,
          humanReadable: false,
        )
        ..barcode(0, 0, Epl2Barcode.upcA, '03600029145', narrow: 3, wide: 6, height: 60)
        ..barcode(0, 0, Epl2Barcode.code128Auto, 'ABC-123', narrow: 1, wide: 2, height: 50);
      expect(
        text(b.takeBytes()),
        'B0,0,0,E30,2,4,60,B,"590123412345"\n'
        'B0,0,0,E80,2,4,60,N,"9638507"\n'
        'B0,0,0,UA0,3,6,60,B,"03600029145"\n'
        'B0,0,0,1,1,2,50,B,"ABC-123"\n',
      );
      expect(
        () => Epl2Builder().barcode(0, 0, Epl2Barcode.ean13, '1', narrow: 1, wide: 2, height: 5),
        throwsRangeError,
      );
      expect(
        () => Epl2Builder().barcode(
          0,
          0,
          Epl2Barcode.code128Auto,
          '1',
          narrow: 1,
          wide: 31,
          height: 5,
        ),
        throwsRangeError,
      );
    });

    test('LO / LE / X / R / P / xa / U / UQ', () {
      final b = Epl2Builder()
        ..lineBlack(50, 200, 400, 20)
        ..lineXor(200, 50, 20, 400)
        ..box(50, 200, 5, 400, 20)
        ..referencePoint(10, 0)
        ..print(1)
        ..print(5, 2)
        ..autoSense()
        ..printConfiguration()
        ..configurationInquiry();
      expect(
        text(b.takeBytes()),
        'LO50,200,400,20\nLE200,50,20,400\nX50,200,5,400,20\nR10,0\nP1\nP5,2\nxa\nU\nUQ\n',
      );
    });

    test('parameter ranges', () {
      expect(() => Epl2Builder().density(16), throwsRangeError);
      expect(() => Epl2Builder().speed(7), throwsRangeError);
      expect(() => Epl2Builder().text(0, 0, 'x', hMul: 7), throwsRangeError);
      expect(() => Epl2Builder().text(0, 0, 'x', vMul: 10), throwsRangeError);
      expect(() => Epl2Builder().formLength(100, const Epl2Gap(15)), throwsRangeError);
      expect(() => Epl2Builder(dpi: 300).formLength(100, const Epl2Gap(17)), throwsRangeError);
      expect(() => Epl2Builder().print(0), throwsRangeError);
      expect(() => Epl2Builder().text(-1, 0, 'x'), throwsRangeError);
      expect(() => Epl2Builder(dpi: 600), throwsArgumentError);
    });

    test('GW reproduces Zebra KB 16x16 box byte-for-byte', () {
      // https://cpws.zebra.com/cpws/docs/eltron/gw_command.htm: a 16x16
      // box at 100,100; data rows 0000, 14 x 7FFE, 0000 (0 = black dot).
      final box = MonoBitmap(16, 16);
      for (var y = 0; y < 16; y++) {
        for (var x = 0; x < 16; x++) {
          if (y == 0 || y == 15 || x == 0 || x == 15) box.setPixel(x, y, true);
        }
      }
      final b = Epl2Builder()..graphic(100, 100, box);
      final expected = <int>[
        ...ascii.encode('GW100,100,2,16,'),
        0x00,
        0x00,
        for (var i = 0; i < 14; i++) ...[0x7F, 0xFE],
        0x00,
        0x00,
        0x0A,
      ];
      expect(b.takeBytes(), expected);
    });
  });
}
