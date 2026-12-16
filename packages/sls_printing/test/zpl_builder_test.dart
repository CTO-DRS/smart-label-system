import 'dart:convert';

import 'package:sls_printing/sls_printing.dart';
import 'package:test/test.dart';

void main() {
  test('ZPL golden format (ZPL II Programming Guide 45541L-004)', () {
    final bmp = MonoBitmap(8, 2)
      ..setPixel(0, 0, true)
      ..setPixel(7, 1, true);
    final z = ZplBuilder()
      ..darkness(20)
      ..start()
      ..labelSize(406, 203)
      ..media(ZplMedia.gap)
      ..speed(3)
      ..text(10, 20, 'Price 9.50', heightDots: 30)
      ..barcode(10, 60, ZplBarcode.code128, 'AB12', module: 2, height: 50)
      ..barcode(
        10,
        120,
        ZplBarcode.ean13,
        '590123412345',
        module: 2,
        height: 50,
        humanReadable: false,
      )
      ..box(0, 0, 406, 203, 3)
      ..graphic(300, 10, bmp)
      ..end(copies: 2);
    expect(
      ascii.decode(z.takeBytes()),
      '~SD20\n^XA\n^PW406\n^LL203\n^LH0,0\n^MNY\n^PR3\n'
      '^FO10,20^A0N,30,30^FH^FDPrice 9.50^FS\n'
      '^FO10,60^BY2,2.0,50^BCN,50,Y,N,N^FH^FDAB12^FS\n'
      '^FO10,120^BY2,2.0,50^BEN,50,N,N^FH^FD590123412345^FS\n'
      '^FO0,0^GB406,203,3^FS\n'
      '^FO300,10^GFA,2,2,1,8001^FS\n'
      '^PQ2\n^XZ\n',
    );
  });

  test('ZPL field escapes control prefixes with ^FH (p.141)', () {
    expect(zplFieldData('a^b~c_d\n'), '^FH^FDa_5Eb_7Ec_5Fd^FS');
    expect(() => zplFieldData('عربي'), throwsA(isA<PrinterEncodingException>()));
  });

  test('ZPL ranges', () {
    expect(() => ZplBuilder().darkness(31), throwsRangeError);
    expect(
      () => ZplBuilder().barcode(0, 0, ZplBarcode.code39, 'A', module: 11, height: 9),
      throwsRangeError,
    );
  });
}
