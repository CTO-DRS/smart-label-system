import 'dart:convert';

import 'package:sls_core/sls_core.dart';
import 'package:sls_printing/sls_printing.dart';
import 'package:test/test.dart';

import 'helpers.dart';

void main() {
  // 50 x 25 mm label @203 dpi = 400 x 200 dots.
  final doc = docOf([
    TextElement(c('t', 200, 200, 3000, 400), text: 'Rice "5kg"'),
    BarcodeElement(
      c('b', 200, 900, 3500, 1200),
      symbology: BarcodeSymbology.ean13,
      data: '5901234123457',
    ),
    RectElement(c('r', 0, 0, 5000, 2500)),
  ]);

  test('EPL2 job golden bytes (hybrid with no bitmap = native)', () async {
    // The border rect overlaps nothing raster, so everything is native.
    final p = PrintPlanner(printer: tlp(203), profile: media());
    final plan = await p.plan(doc, BoxRasterizer());
    final bytes = encodeEpl2([plan], media(), copies: 2);
    expect(
      latin1.decode(bytes),
      '\nq400\nQ200,24\nS3\nD8\nZT\n'
      'N\n'
      'A16,16,0,2,2,2,N,"Rice \\"5kg\\""\n'
      'B16,72,0,E30,2,4,72,B,"590123412345"\n'
      'X0,0,2,400,200\n'
      'P2\n',
    );
  });

  test('EPL2 job with a GW block: header, binary payload, then P', () async {
    final d = docOf([
      TextElement(c('t', 200, 200, 3000, 400), text: 'OK'),
      QrElement(c('q', 3800, 1300, 1000, 1000), data: 'x'),
    ]);
    final plan = await PrintPlanner(printer: tlp(203), profile: media()).plan(d, BoxRasterizer());
    final bytes = encodeEpl2([plan, plan], media());
    final block = plan.items.whereType<RasterBlock>().single;
    final head = 'GW${block.x},${block.y},${block.bitmap.bytesPerRow},${block.bitmap.height},';
    final s = latin1.decode(bytes);
    expect(s.indexOf(head), greaterThan(0));
    final start = s.indexOf(head) + head.length;
    final payload = bytes.sublist(start, start + block.bitmap.bits.length);
    expect(payload, block.bitmap.toEpl2GwData());
    expect(bytes[start + block.bitmap.bits.length], 0x0A);
    expect('N\n'.allMatches(s).length, 2); // one image per plan
    expect(s.endsWith('P1\n'), isTrue);
  });

  test('media: black mark, continuous, gap clamped to 16..240 dots', () {
    final bm = PrinterProfile(
      id: 'a',
      printerId: 'p1',
      name: 'n',
      widthHmm: 5000,
      heightHmm: 2500,
      media: MediaType.blackMark,
      gapHmm: 300,
    );
    expect(epl2Media(bm, 203), isA<Epl2BlackMark>());
    final cont = PrinterProfile(
      id: 'a',
      printerId: 'p1',
      name: 'n',
      widthHmm: 5000,
      heightHmm: 2500,
      media: MediaType.continuous,
    );
    expect(epl2Media(cont, 203), isA<Epl2Continuous>());
    final tiny = PrinterProfile(
      id: 'a',
      printerId: 'p1',
      name: 'n',
      widthHmm: 5000,
      heightHmm: 2500,
      gapHmm: 50,
    );
    expect((epl2Media(tiny, 203) as Epl2Gap).gapDots, 16);
  });

  test('ZPL job from the same plan', () async {
    final plan = await PrintPlanner(printer: tlp(203), profile: media()).plan(doc, BoxRasterizer());
    final s = ascii.decode(encodeZpl([plan], media()));
    expect(s, startsWith('~SD16\n^XA\n^PW400\n^LL200\n'));
    expect(s, contains('^FO16,16^A0N,32,32^FH^FDRice "5kg"^FS'));
    expect(s, contains('^BEN,72,Y,N^FH^FD590123412345^FS'));
    expect(s, endsWith('^PQ1\n^XZ\n'));
  });
}
