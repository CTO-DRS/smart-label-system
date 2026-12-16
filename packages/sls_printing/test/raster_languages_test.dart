import 'dart:convert';

import 'package:sls_core/sls_core.dart';
import 'package:sls_printing/sls_printing.dart';
import 'package:test/test.dart';

import 'helpers.dart';

/// 8 × 1 mm label @203 dpi = 64 × 8 dots; a filled 4 mm rect on the left
/// half makes every row FF FF FF FF 00 00 00 00.
final tiny = docOf(
  [RectElement(c('r', 0, 0, 400, 100, style: const ElementStyle(fillColor: 0xFF000000)))],
  w: 800,
  h: 100,
);
final tinyMedia = media(w: 800, h: 100);

Future<PrintPlan> planFor(PrinterLanguage l, LabelDocument d, PrinterProfile p) =>
    PrintPlanner(printer: printerFor(l), profile: p).plan(d, BoxRasterizer());

const row = [0xFF, 0xFF, 0xFF, 0xFF, 0, 0, 0, 0];

void main() {
  group('ESC/POS', () {
    test('job golden: ESC @, GS v 0 band, GS V 66 0 per copy', () async {
      final plan = await planFor(PrinterLanguage.escpos, tiny, tinyMedia);
      final bytes = const EscPosEncoder().encode([plan], tinyMedia, copies: 2);
      final label = [
        0x1D, 0x76, 0x30, 0x00, 8, 0, 8, 0, // GS v 0 m=0, 8 bytes x 8 rows
        for (var i = 0; i < 8; i++) ...row,
        0x1D, 0x56, 66, 0, // GS V 66 0
      ];
      expect(bytes, [0x1B, 0x40, ...label, ...label]);
    });

    test('no cutter: LF instead of GS V', () async {
      final plan = await planFor(PrinterLanguage.escpos, tiny, tinyMedia);
      final bytes = const EscPosEncoder(cut: false).encode([plan], tinyMedia);
      expect(bytes.last, 0x0A);
      expect(bytes.length, 2 + 8 + 64 + 1);
    });

    test('tall labels are split into bands of at most 255 rows', () {
      final b = EscPosBuilder()..raster(MonoBitmap(16, 300));
      final out = b.takeBytes();
      expect(out.sublist(0, 8), [0x1D, 0x76, 0x30, 0, 2, 0, 255, 0]);
      final second = 8 + 2 * 255;
      expect(out.sublist(second, second + 8), [0x1D, 0x76, 0x30, 0, 2, 0, 45, 0]);
      expect(out.length, 8 + 510 + 8 + 90);
    });

    test('everything is planned as one full-label bitmap', () {
      final d = docOf([
        TextElement(c('t', 200, 200, 3000, 400), text: 'OK'),
        RectElement(c('r', 0, 0, 5000, 2500)),
      ]);
      final p = PrintPlanner(printer: printerFor(PrinterLanguage.escpos), profile: media());
      expect(p.effectiveMode, PlanMode.fullRaster);
      expect(p.decide(d).map((x) => x.reason).toSet(), {'language_raster_only'});
    });
  });

  group('CPCL', () {
    test('job golden: start line, EG hex (1 = black), FORM, PRINT', () async {
      final plan = await planFor(PrinterLanguage.cpcl, tiny, tinyMedia);
      final s = latin1.decode(const CpclEncoder().encode([plan], tinyMedia, copies: 3));
      expect(
        s,
        '! 0 200 200 8 3\r\n'
        'EG 8 8 0 0 ${'FFFFFFFF00000000' * 8}\r\n'
        'FORM\r\n'
        'PRINT\r\n',
      );
    });

    test('continuous media: no FORM; quantity is chunked at 1024', () async {
      final cont = PrinterProfile(
        id: 'c',
        printerId: 'p1',
        name: 'n',
        widthHmm: 800,
        heightHmm: 100,
        media: MediaType.continuous,
      );
      final plan = await planFor(PrinterLanguage.cpcl, tiny, cont);
      final s = latin1.decode(const CpclEncoder().encode([plan], cont, copies: 1500));
      expect(s, isNot(contains('FORM')));
      expect(s, contains('! 0 200 200 8 1024\r\n'));
      expect(s, contains('! 0 200 200 8 476\r\n'));
    });
  });

  group('raster EPL2 (language raster)', () {
    test('one GW block covering the label', () async {
      final plan = await planFor(PrinterLanguage.raster, tiny, tinyMedia);
      final s = latin1.decode(const Epl2Encoder(raster: true).encode([plan], tinyMedia));
      expect(s, contains('GW0,0,8,8,'));
    });
  });
}
