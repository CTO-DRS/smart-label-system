import 'package:sls_printing/sls_printing.dart';
import 'package:test/test.dart';

void main() {
  test('printable ASCII detection', () {
    expect(isPrintableAscii('ABC 123 ~!'), isTrue);
    expect(isPrintableAscii('é'), isFalse);
    expect(isPrintableAscii('سعر'), isFalse);
    expect(isPrintableAscii('a\tb'), isFalse);
  });

  test('control characters are removed (CR/LF end a command, p.23)', () {
    expect(stripControls('A\r\nB\x06C\x7FD\x00'), 'ABCD');
    expect(stripControls('سعر\n10'), 'سعر10');
  });

  test('EPL2 quoting', () {
    expect(epl2Quoted('plain'), '"plain"');
    expect(epl2Quoted(r'5" \ x'), r'"5\" \\ x"');
    expect(epl2Quoted('"\nN\nP99'), r'"\"NP99"'); // injection attempt stays inside quotes
    expect(() => epl2Quoted('ريال'), throwsA(isA<PrinterEncodingException>()));
  });
}
