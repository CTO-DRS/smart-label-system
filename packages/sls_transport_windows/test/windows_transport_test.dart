import 'dart:io';

import 'package:sls_printing/sls_printing.dart';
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

  test('EnumPrinters level 2 returns names with driver names', () {
    final list = listWindowsPrinterDetails();
    expect(list.every((p) => p.name.isNotEmpty), isTrue);
    // ignore: avoid_print
    print('Windows printers: ${[for (final p in list) '${p.name} [${p.driverName}]']}');
  }, skip: Platform.isWindows ? false : 'Windows only');

  test(
    'GDI system-driver job through Microsoft Print to PDF writes a PDF',
    () async {
      const pdfPrinter = 'Microsoft Print to PDF';
      if (!listWindowsPrinters().contains(pdfPrinter)) {
        markTestSkipped('no "$pdfPrinter" on this machine');
        return;
      }
      final out = File('${Directory.systemTemp.createTempSync('sls_gdi').path}\\label.pdf');
      final bmp = MonoBitmap(400, 200)
        ..fillRect(0, 0, 400, 4)
        ..fillRect(0, 196, 400, 4)
        ..fillRect(100, 50, 200, 100);
      await GdiLabelPrinter(pdfPrinter, outputFile: out.path).printPages([
        SystemPrintPage(bitmap: bmp, widthHmm: 5000, heightHmm: 2500, dpi: 203, copies: 2),
      ]);
      // The spooler finishes the file asynchronously.
      for (var i = 0; i < 60 && (!out.existsSync() || out.lengthSync() == 0); i++) {
        await Future<void>.delayed(const Duration(milliseconds: 500));
      }
      expect(out.existsSync(), isTrue);
      expect(String.fromCharCodes(out.readAsBytesSync().take(5)), '%PDF-');
    },
    skip: Platform.isWindows ? false : 'Windows only',
    timeout: const Timeout(Duration(seconds: 90)),
  );

  test('GdiLabelPrinter validates its arguments (any OS)', () async {
    expect(() => GdiLabelPrinter(''), throwsArgumentError);
    expect(GdiLabelPrinter('X').describe, 'gdi://X');
    await expectLater(GdiLabelPrinter('X').printPages(const []), throwsArgumentError);
  });
}
