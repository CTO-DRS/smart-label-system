import 'package:sls_core/sls_core.dart';
import 'package:sls_printing/sls_printing.dart';
import 'package:test/test.dart';

import 'helpers.dart';

void main() {
  test('encoderFor covers every language except the system driver', () {
    for (final l in PrinterLanguage.values) {
      final e = encoderFor(l);
      if (l == PrinterLanguage.systemDriver) {
        expect(e, isNull);
      } else {
        expect(e!.language, l);
        expect(e.capabilities, same(capabilitiesOf(l)));
      }
    }
  });

  test('capabilities: native EPL2/ZPL, partial TSPL, raster-only others', () {
    expect(capabilitiesOf(PrinterLanguage.epl2).rasterOnly, isFalse);
    expect(capabilitiesOf(PrinterLanguage.zpl).nativeText, isTrue);
    final t = capabilitiesOf(PrinterLanguage.tspl);
    expect((t.nativeText, t.nativeBarcode, t.nativeShapes), (false, true, true));
    for (final l in [
      PrinterLanguage.raster,
      PrinterLanguage.escpos,
      PrinterLanguage.cpcl,
      PrinterLanguage.systemDriver,
    ]) {
      expect(capabilitiesOf(l).rasterOnly, isTrue, reason: l.name);
    }
  });

  test('planner takes dpi, head width and memory from the printer (203/300/600)', () {
    final doc = docOf([RectElement(c('r', 0, 0, 5000, 2500))]);
    for (final (dpi, w, h) in [(203, 400, 200), (300, 591, 295), (600, 1181, 591)]) {
      final p = PrintPlanner(
        printer: printerFor(PrinterLanguage.zpl, dpi: dpi, maxWidthDots: 2456),
        profile: media(),
      );
      expect((p.widthDots, p.heightDots), (w, h), reason: '$dpi dpi');
      expect(p.decide(doc).single.path, ElementPath.native);
    }
    // Head narrower than the label: rejected with the head width in mm.
    final narrow = PrintPlanner(
      printer: printerFor(PrinterLanguage.tspl, dpi: 300, maxWidthDots: 384),
      profile: media(),
    );
    expect(
      () => narrow.decide(doc),
      throwsA(isA<PlanningException>().having((e) => e.code, 'code', 'label.too_wide')),
    );
    // Memory comes from the printer record.
    final small = PrinterInfo(
      id: 'p',
      displayName: 'p',
      model: 'm',
      language: PrinterLanguage.escpos,
      transport: TransportKind.tcp,
      dpi: 600,
      maxWidthDots: 2456,
      imageMemoryBytes: 16 * 1024,
    );
    expect(
      () => PrintPlanner(printer: small, profile: media()).decide(doc),
      throwsA(isA<PlanningException>().having((e) => e.code, 'code', 'memory.image_buffer')),
    );
  });

  test('resolveCopies validates', () {
    final plan = PrintPlan(
      dpi: 203,
      widthDots: 8,
      heightDots: 8,
      items: const [],
      decisions: const [],
      imageBufferBytes: 8,
      memoryBytes: 1 << 20,
    );
    expect(resolveCopies([plan], 2, null), [2]);
    expect(resolveCopies([plan], 2, [5]), [5]);
    expect(() => resolveCopies([], 1, null), throwsArgumentError);
    expect(() => resolveCopies([plan], 0, null), throwsRangeError);
  });

  test('composeLabel draws blocks, bars and box outlines; rejects native text', () {
    final bmp = MonoBitmap(8, 2)..fillRect(0, 0, 8, 2);
    final plan = PrintPlan(
      dpi: 203,
      widthDots: 40,
      heightDots: 20,
      items: [
        RasterBlock(0, 0, bmp),
        const NativeFill(10, 10, 5, 1),
        const NativeBox(20, 5, 10, 10, 1),
      ],
      decisions: const [],
      imageBufferBytes: 100,
      memoryBytes: 1 << 20,
    );
    final out = composeLabel(plan);
    expect(out.getPixel(7, 1), isTrue);
    expect(out.getPixel(12, 10), isTrue);
    expect(out.getPixel(20, 9), isTrue); // left edge of the box
    expect(out.getPixel(25, 9), isFalse); // inside the box
    final withText = PrintPlan(
      dpi: 203,
      widthDots: 40,
      heightDots: 20,
      items: const [NativeText(0, 0, 'A', Epl2Font.f1, 1)],
      decisions: const [],
      imageBufferBytes: 100,
      memoryBytes: 1 << 20,
    );
    expect(() => composeLabel(withText), throwsStateError);
  });
}
