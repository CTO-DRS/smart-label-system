import 'package:sls_core/sls_core.dart';
import 'package:sls_printing/sls_printing.dart';
import 'package:test/test.dart';

/// Decodes the digits of an EAN-13 from module runs (L/G/R tables) so the
/// test checks the actual symbol, not just its size.
String decodeEan13(LinearSymbol s) {
  final mods = <int>[];
  for (var i = 0; i < s.runs.length; i++) {
    mods.addAll(List.filled(s.runs[i], i.isEven ? 1 : 0));
  }
  const l = [
    '0001101',
    '0011001',
    '0010011',
    '0111101',
    '0100011',
    '0110001',
    '0101111',
    '0111011',
    '0110111',
    '0001011',
  ];
  const first = [
    'LLLLLL',
    'LLGLGG',
    'LLGGLG',
    'LLGGGL',
    'LGLLGG',
    'LGGLLG',
    'LGGGLL',
    'LGLGLG',
    'LGLGGL',
    'LGGLGL',
  ];
  String inv(String p) => p.split('').map((c) => c == '1' ? '0' : '1').join();
  final g = [for (final p in l) inv(p).split('').reversed.join()];
  final r = [for (final p in l) inv(p)];
  var parity = '', digits = '';
  for (var i = 0; i < 6; i++) {
    final p = mods.sublist(3 + i * 7, 10 + i * 7).join();
    final li = l.indexOf(p);
    if (li >= 0) {
      digits += '$li';
      parity += 'L';
    } else {
      digits += '${g.indexOf(p)}';
      parity += 'G';
    }
  }
  for (var i = 0; i < 6; i++) {
    digits += '${r.indexOf(mods.sublist(50 + i * 7, 57 + i * 7).join())}';
  }
  return '${first.indexOf(parity)}$digits';
}

void main() {
  test('EAN-13 encodes to 95 modules and decodes back (check digit added)', () {
    final s = encodeLinear(BarcodeSymbology.ean13, '590123412345');
    expect(s.text, '5901234123457');
    expect(s.modules, 95);
    expect(s.runs.take(3), [1, 1, 1]); // start guard
    expect(decodeEan13(s), '5901234123457');
    expect(decodeEan13(encodeLinear(BarcodeSymbology.ean13, '4006381333931')), '4006381333931');
  });

  test('EAN-8 = 67 modules, UPC-A = 95 modules', () {
    expect(encodeLinear(BarcodeSymbology.ean8, '9638507').modules, 67);
    expect(encodeLinear(BarcodeSymbology.ean8, '96385074').text, '96385074');
    expect(encodeLinear(BarcodeSymbology.upca, '03600029145').modules, 95);
  });

  test('Code 39: 13 modules per char incl. gap, start/stop added', () {
    final s = encodeLinear(BarcodeSymbology.code39, 'AB1');
    expect(s.modules, 5 * 13 - 1);
    expect(s.runs.length.isOdd, isTrue);
  });

  test('Code 128: (11 x symbols) + 2 stop modules', () {
    final s = encodeLinear(BarcodeSymbology.code128, 'ABC');
    // start B + 3 data + check = 5 symbols x 11 + stop 13
    expect(s.modules, 5 * 11 + 13);
  });

  test('invalid data is rejected with the sls_core reason', () {
    expect(
      () => encodeLinear(BarcodeSymbology.ean13, '5901234123458'),
      throwsA(isA<SymbolEncodingException>()),
    );
    expect(
      () => encodeLinear(BarcodeSymbology.code39, 'abc'),
      throwsA(isA<SymbolEncodingException>()),
    );
  });

  test('QR: version 1 is 21x21 with finder patterns', () {
    final q = encodeQr('HELLO', QrErrorCorrection.m);
    expect(q.size, 21);
    for (final (ox, oy) in [(0, 0), (14, 0), (0, 14)]) {
      expect(q.isDark(ox, oy), isTrue);
      expect(q.isDark(ox + 1, oy + 1), isFalse);
      expect(q.isDark(ox + 3, oy + 3), isTrue);
    }
    expect(encodeQr('https://example.com/ar/منتج', QrErrorCorrection.h).size, greaterThan(21));
    expect(() => encodeQr('', QrErrorCorrection.l), throwsA(isA<SymbolEncodingException>()));
  });

  test('integer module layout', () {
    final s = encodeLinear(BarcodeSymbology.ean8, '9638507');
    expect(fitModuleDots(s.modules, 300), 4);
    final bars = linearBars(s, 2, 40);
    expect(bars.first, (0, 0, 2, 40));
    final last = bars.last;
    expect(last.$1 + last.$3, s.modules * 2);
  });
}
