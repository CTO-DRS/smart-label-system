import 'dart:convert';

import 'package:sls_core/sls_core.dart';
import 'package:sls_printing/sls_printing.dart';
import 'package:test/test.dart';

import 'helpers.dart';

void main() {
  group('TsplBuilder', () {
    test('every command, CR LF terminated (golden)', () {
      final b = TsplBuilder()
        ..size(5000, 2550)
        ..gap(300)
        ..blackLine(250, extraHmm: 100)
        ..speed(4)
        ..density(10)
        ..direction(1)
        ..clear()
        ..text(10, 20, 'A "q"', font: '2', xMul: 2, yMul: 3)
        ..barcode(30, 40, TsplBarcode.code128, 'AB12', height: 50, narrow: 2, wide: 2)
        ..qrcode(5, 6, 'SLS', ecc: TsplQrEcc.h, cellWidth: 3)
        ..bar(1, 2, 300, 4)
        ..box(0, 0, 399, 199, 3)
        ..print(copies: 2);
      expect(
        latin1.decode(b.takeBytes()),
        'SIZE 50 mm,25.5 mm\r\n'
        'GAP 3 mm,0 mm\r\n'
        'BLINE 2.5 mm,1 mm\r\n'
        'SPEED 4\r\n'
        'DENSITY 10\r\n'
        'DIRECTION 1\r\n'
        'CLS\r\n'
        'TEXT 10,20,"2",0,2,3,"A \\["]q\\["]"\r\n'
        'BARCODE 30,40,"128",50,1,0,2,2,"AB12"\r\n'
        'QRCODE 5,6,H,3,A,0,"SLS"\r\n'
        'BAR 1,2,300,4\r\n'
        'BOX 0,0,399,199,3\r\n'
        'PRINT 1,2\r\n',
      );
    });

    test('continuous media is GAP 0,0; ranges are enforced', () {
      expect(latin1.decode((TsplBuilder()..gap(0)).takeBytes()), 'GAP 0,0\r\n');
      expect(() => TsplBuilder().density(16), throwsRangeError);
      expect(() => TsplBuilder().direction(2), throwsRangeError);
      expect(() => TsplBuilder().box(10, 10, 5, 20, 1), throwsRangeError);
      expect(() => TsplBuilder().text(0, 0, 'نص'), throwsArgumentError);
      expect(
        () => TsplBuilder().barcode(0, 0, TsplBarcode.ean13, 'a"b', height: 9, narrow: 2, wide: 2),
        throwsArgumentError,
      );
    });

    test('BITMAP: header, inverted binary payload (0 = printed dot), CR LF', () {
      final bmp = MonoBitmap(10, 2)
        ..setPixel(0, 0, true)
        ..setPixel(9, 1, true);
      final bytes = (TsplBuilder()..bitmap(7, 8, bmp)).takeBytes();
      final head = latin1.encode('BITMAP 7,8,2,2,0,');
      expect(bytes.sublist(0, head.length), head);
      // Row 0: dot 0 black -> 0x7F, padding white -> 0xFF. Row 1: dot 9 black.
      expect(bytes.sublist(head.length), [0x7F, 0xFF, 0xFF, 0xBF, 0x0D, 0x0A]);
    });
  });

  group('TsplEncoder', () {
    final doc = docOf([
      BarcodeElement(
        c('b', 200, 900, 3500, 1200),
        symbology: BarcodeSymbology.ean13,
        data: '5901234123457',
      ),
      RectElement(c('r', 0, 0, 5000, 2500)),
    ]);

    test('native job golden (bar code + box)', () async {
      final plan = await PrintPlanner(
        printer: printerFor(PrinterLanguage.tspl),
        profile: media(),
      ).plan(doc, BoxRasterizer());
      final bytes = const TsplEncoder().encode([plan], media(), copies: 2);
      expect(
        latin1.decode(bytes),
        'SIZE 50 mm,25 mm\r\n'
        'GAP 3 mm,0 mm\r\n'
        'SPEED 3\r\n'
        'DENSITY 8\r\n'
        'DIRECTION 1\r\n'
        'CLS\r\n'
        'BARCODE 16,72,"EAN13",72,1,0,2,2,"590123412345"\r\n'
        'BOX 0,0,400,200,2\r\n'
        'PRINT 1,2\r\n',
      );
    });

    test('text is a bitmap on TSPL (font pitch differs from EPL2)', () async {
      final d = docOf([TextElement(c('t', 200, 200, 3000, 400), text: 'OK')]);
      final p = PrintPlanner(printer: printerFor(PrinterLanguage.tspl), profile: media());
      final decisions = p.decide(d);
      expect(decisions.single.path, ElementPath.raster);
      expect(decisions.single.reason, 'not_native_tspl');
      final plan = await p.plan(d, BoxRasterizer());
      final s = latin1.decode(const TsplEncoder().encode([plan, plan], media()));
      expect('CLS\r\n'.allMatches(s).length, 2);
      expect(s, contains('BITMAP '));
      expect(s.endsWith('PRINT 1,1\r\n'), isTrue);
    });

    test('black mark and continuous media, copies per plan', () async {
      final bm = PrinterProfile(
        id: 'a',
        printerId: 'p1',
        name: 'n',
        widthHmm: 5000,
        heightHmm: 2500,
        media: MediaType.blackMark,
        gapHmm: 400,
        direction: PrintDirection.bottomFirst,
      );
      final plan = await PrintPlanner(
        printer: printerFor(PrinterLanguage.tspl),
        profile: bm,
      ).plan(doc, BoxRasterizer());
      final s = latin1.decode(const TsplEncoder().encode([plan, plan], bm, copiesPerPlan: [3, 1]));
      expect(s, contains('BLINE 4 mm,0 mm\r\n'));
      expect(s, contains('DIRECTION 0\r\n'));
      expect(s, contains('PRINT 1,3\r\n'));
      expect(
        () => const TsplEncoder().encode([plan], bm, copiesPerPlan: [1, 2]),
        throwsArgumentError,
      );
    });
  });
}
