import 'dart:io';

import 'package:sls_core/sls_core.dart';
import 'package:sls_printing/sls_printing.dart';
import 'package:test/test.dart';

import 'helpers.dart';

/// One character per dot: `.` blank, `#` bitmap, `N` native, `t` native text.
String ascii(ThermalPreview p) {
  const ch = {
    DotKind.blank: '.',
    DotKind.bitmap: '#',
    DotKind.native: 'N',
    DotKind.nativeText: 't',
  };
  return [
    for (var y = 0; y < p.height; y++)
      [for (var x = 0; x < p.width; x++) ch[p.kindAt(x, y)]].join(),
  ].join('\n');
}

/// Text golden: set SLS_UPDATE_GOLDENS=1 to rewrite.
void expectGolden(String actual, String name) {
  final f = File('test/goldens/$name.txt');
  if (Platform.environment['SLS_UPDATE_GOLDENS'] == '1') {
    f.writeAsStringSync('$actual\n');
  }
  expect(actual, f.readAsStringSync().trimRight());
}

PrintPlan plan(List<PlanItem> items, {int w = 40, int h = 12}) => PrintPlan(
  dpi: 203,
  widthDots: w,
  heightDots: h,
  items: items,
  decisions: const [],
  imageBufferBytes: 0,
  memoryBytes: 0,
);

void main() {
  test('native fill and box outline are placed from their commands', () {
    final p = buildThermalPreview(
      plan([const NativeFill(1, 1, 3, 2), const NativeBox(10, 1, 6, 5, 1)]),
      headDots: 40,
    );
    expect(p.kindAt(1, 1), DotKind.native);
    expect(p.kindAt(3, 2), DotKind.native);
    expect(p.kindAt(4, 1), DotKind.blank);
    expect(p.kindAt(10, 3), DotKind.native, reason: 'left edge');
    expect(p.kindAt(12, 3), DotKind.blank, reason: 'box inside is not burned');
    expect(p.counts[DotKind.native], 6 + (6 * 2 + 3 * 2));
  });

  test('bitmap blocks are copied bit for bit and drawn over native items', () {
    final bmp = MonoBitmap(8, 2)
      ..setPixel(0, 0, true)
      ..setPixel(7, 1, true);
    final p = buildThermalPreview(
      plan([const NativeFill(0, 0, 20, 4), RasterBlock(4, 1, bmp)]),
      headDots: 40,
    );
    expect(p.kindAt(4, 1), DotKind.bitmap);
    expect(p.kindAt(5, 1), DotKind.blank, reason: 'white bitmap dot overwrites the fill');
    expect(p.kindAt(11, 2), DotKind.bitmap);
    expect(p.kindAt(3, 1), DotKind.native);
    expect(p.counts[DotKind.bitmap], 2);
  });

  test('bar code bars come from the same encoder the planner uses', () {
    const bc = NativeBarcode(
      2,
      0,
      symbology: BarcodeSymbology.code128,
      data: 'A1',
      moduleDots: 1,
      heightDots: 6,
      humanReadable: false,
    );
    final sym = encodeLinear(BarcodeSymbology.code128, 'A1');
    final p = buildThermalPreview(plan([bc], w: sym.modules + 4, h: 6), headDots: 400);
    final dark = sym.runs.asMap().entries.where((e) => e.key.isEven).fold(0, (a, e) => a + e.value);
    expect(p.counts[DotKind.native], dark * 6);
    expect(p.kindAt(2, 0), DotKind.native, reason: 'starts with a bar');
  });

  test('native text takes its dots from the reference inside the cell only', () {
    final ref = MonoBitmap(40, 12)..fillRect(0, 0, 40, 12); // all black reference
    const text = NativeText(2, 2, 'AB', Epl2Font.f1, 1); // cell 16 x 12 at 203 dpi
    final p = buildThermalPreview(plan([text]), headDots: 40, reference: ref);
    expect(p.counts[DotKind.nativeText], 16 * 10, reason: 'cell clipped to the label');
    expect(p.kindAt(1, 2), DotKind.blank);
    final noRef = buildThermalPreview(plan([text]), headDots: 40);
    expect(noRef.counts[DotKind.nativeText], 16 * 10);
  });

  test('clipped parts: past the stock and past the head, offsets applied', () {
    final printer = printerFor(PrinterLanguage.epl2, maxWidthDots: 448); // 56 mm head
    final profile = media(w: 4000, h: 3000, dx: 16);
    final doc = docOf(
      [
        TextElement(c('in', 200, 200, 1000, 300), text: 'OK'),
        TextElement(c('wide', 3000, 200, 3000, 300), text: 'Too wide'),
        RectElement(c('low', 200, 2800, 500, 400)),
      ],
      w: 5000,
      h: 3000,
    );
    final pl = PrintPlanner(printer: printer, profile: profile, mode: PlanMode.fullRaster);
    final p = buildThermalPreview(
      pl.assemble(doc, pl.decide(doc), MonoBitmap(pl.widthDots, pl.heightDots)),
      headDots: printer.maxWidthDots,
      doc: doc,
      offsetXDots: profile.offsetXDots,
    );
    expect(p.clippedIds, {'wide', 'low'});
    final wide = p.clipped.firstWhere((x) => x.elementId == 'wide');
    expect(wide.edge, ClipEdge.right);
    expect(wide.pastHead, isTrue, reason: '30 + 30 mm + offset > 56 mm head');
    expect(wide.dots, hmmToDots(6000, 203) + 16 - pl.widthDots);
    final low = p.clipped.firstWhere((x) => x.elementId == 'low');
    expect((low.edge, low.pastHead), (ClipEdge.bottom, false));
  });

  test('runs() gives one rectangle per stretch of equal dots', () {
    final p = buildThermalPreview(plan([const NativeFill(3, 0, 5, 1)], h: 1), headDots: 40);
    expect(p.runs(0).toList(), [(3, 5, DotKind.native)]);
  });

  test('golden: hybrid price label (native text, box, EAN-13, Arabic bitmap)', () async {
    final printer = printerFor(PrinterLanguage.epl2);
    final profile = media(w: 2000, h: 1200);
    final doc = docOf(
      [
        TextElement(
          c('t', 100, 50, 1000, 300, style: const ElementStyle(fontSizePt: 6)),
          text: 'RICE',
        ),
        TextElement(c('ar', 1200, 50, 700, 300), text: 'أرز'),
        RectElement(c('r', 100, 420, 1800, 200, style: const ElementStyle(strokeWidth: 30))),
        BarcodeElement(
          c('b', 100, 650, 1800, 500),
          symbology: BarcodeSymbology.ean8,
          data: '9638507',
        ),
      ],
      w: 2000,
      h: 1200,
    );
    final pl = PrintPlanner(printer: printer, profile: profile);
    final rplan = await pl.plan(doc, BoxRasterizer());
    expect(rplan.path, PrintPath.hybrid);
    expect(rplan.decisions.first.path, ElementPath.native);
    final ref = await BoxRasterizer().rasterize(doc, dpi: 203);
    final p = buildThermalPreview(rplan, headDots: printer.maxWidthDots, doc: doc, reference: ref);
    expect(p.clipped, isEmpty);
    expect(p.counts[DotKind.nativeText], greaterThan(0));
    expectGolden(ascii(p), 'thermal_hybrid_price');
  });
}
