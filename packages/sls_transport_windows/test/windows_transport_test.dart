import 'dart:io';

import 'package:sls_transport_windows/sls_transport_windows.dart';
import 'package:test/test.dart';

void main() {
  test('argument validation (any OS)', () {
    expect(() => WinspoolTransport(' '), throwsArgumentError);
    expect(() => SerialTransport('/dev/ttyS0'), throwsArgumentError);
    expect(SerialTransport('COM3').describe, 'serial://COM3@9600');
    expect(WinspoolTransport('ZDesigner TLP 2844').describe, 'winspool://ZDesigner TLP 2844');
  });

  test('EnumPrinters runs on Windows and returns names', () {
    final names = listWindowsPrinters();
    // GitHub windows-latest normally has "Microsoft Print to PDF"; just
    // assert the call works and returns non-empty strings.
    expect(names.every((n) => n.isNotEmpty), isTrue);
    // ignore: avoid_print
    print('Windows printers: $names');
  }, skip: Platform.isWindows ? false : 'Windows only');

  test('opening a printer that does not exist fails cleanly', () async {
    final t = WinspoolTransport('No Such Printer 123');
    await expectLater(t.open(), throwsA(anything));
    await t.close();
  }, skip: Platform.isWindows ? false : 'Windows only');
}
