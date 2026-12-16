import 'package:sls_core/sls_core.dart';
import 'package:sls_printing/sls_printing.dart';
import 'package:test/test.dart';

import 'helpers.dart';

Map<String, ElementDecision> byId(List<ElementDecision> d) => {for (final x in d) x.elementId: x};

void main() {
  final planner = PrintPlanner(printer: tlp(203), profile: media());

  test('Latin text and EAN-13 are native; Arabic, QR, image, ellipse are bitmaps', () {
    final doc = docOf([
      TextElement(c('t1', 200, 100, 3000, 400), text: 'Rice 5kg'),
      TextElement(c('t2', 200, 600, 3000, 400), text: 'أرز بسمتي'),
      BarcodeElement(
        c('b', 200, 1100, 3500, 1200),
        symbology: BarcodeSymbology.ean13,
        data: '590123412345',
      ),
      QrElement(c('q', 4000, 100, 900, 900), data: 'https://x.y'),
      EllipseElement(c('e', 4000, 1200, 800, 500)),
      ImageElement(c('i', 4000, 1800, 600, 600), assetId: 'a'),
    ]);
    final d = byId(planner.decide(doc));
    expect(d['t1']!.path, ElementPath.native);
    expect(d['t2']!.reason, 'non_ascii');
    expect(d['b']!.path, ElementPath.native);
    expect(d['q']!.reason, 'qr_not_native');
    expect(d['e']!.reason, 'ellipse');
    expect(d['i']!.reason, 'image');
  });

  test('text style rules: bold, rtl, custom font, rotation, multiline, colour', () {
    final doc = docOf([
      TextElement(c('bold', 0, 0, 3000, 300, style: const ElementStyle(bold: true)), text: 'A'),
      TextElement(
        c('rtl', 0, 400, 3000, 300, style: const ElementStyle(direction: TextDir.rtl)),
        text: 'A',
      ),
      TextElement(
        c('font', 0, 800, 3000, 300, style: const ElementStyle(fontFamily: 'Cairo')),
        text: 'A',
      ),
      TextElement(c('rot', 0, 1200, 3000, 300, rot: 90), text: 'A'),
      TextElement(c('ml', 0, 1600, 3000, 300), text: 'A\nB'),
      TextElement(
        c('white', 0, 2000, 3000, 300, style: const ElementStyle(strokeColor: 0xFFFFFFFF)),
        text: 'A',
      ),
    ], h: 2500);
    final d = byId(PrintPlanner(printer: tlp(203), profile: media()).decide(doc));
    expect(d['bold']!.reason, 'font_style');
    expect(d['rtl']!.reason, 'rtl');
    expect(d['font']!.reason, 'custom_font');
    expect(d['rot']!.reason, 'rotated');
    expect(d['ml']!.reason, 'multiline');
    expect(d['white']!.reason, 'color');
  });

  test('font fitting picks the closest resident font (p.44 cell sizes)', () {
    // 10 pt @203 dpi = 28.2 dots -> font 2 (16 dots) x2 = 32 beats font 4 x1 = 24
    expect(fitEpl2Font('Abc', 10, 203), (Epl2Font.f2, 2)); // 32 dots
    // 24 pt = 67.7 dots, upper case allowed: font 5 (48) x1 vs font 2 (16) x4 = 64
    expect(fitEpl2Font('ABC', 24, 203), (Epl2Font.f2, 4));
    expect(fitEpl2Font('abc', 6, 203), (Epl2Font.f2, 1));
    expect(
      fitEpl2Font('ABC', 10, 300)!.$1.cellHeight(300) * fitEpl2Font('ABC', 10, 300)!.$2,
      closeTo(41.7, 10),
    );
  });

  test('text too long for its frame becomes a bitmap', () {
    final doc = docOf([TextElement(c('t', 0, 0, 500, 400), text: 'A very long product name')]);
    expect(planner.decide(doc).single.reason, 'too_wide');
  });

  test('a native element overlapping a bitmap is rasterized (graphics print last, p.34)', () {
    final doc = docOf([
      TextElement(c('latin', 200, 200, 3000, 400), text: 'SALE SALE'),
      TextElement(c('arabic', 1500, 300, 2000, 400), text: 'تخفيض'),
      // Native text whose glyphs stop before the bitmap block stays native.
      TextElement(c('short', 200, 1000, 3000, 400), text: 'OK'),
      TextElement(c('arabic2', 1500, 1000, 2000, 400), text: 'نعم'),
      TextElement(c('far', 200, 1800, 2000, 400), text: 'OK'),
    ]);
    final d = byId(planner.decide(doc));
    expect(d['latin']!.reason, 'overlaps_bitmap');
    expect(d['short']!.path, ElementPath.native);
    expect(d['far']!.path, ElementPath.native);
  });

  test('bar code too dense for EPL2 narrow-bar minimum falls back to bitmap', () {
    final doc = docOf([
      BarcodeElement(
        c('b', 0, 0, 1000, 800),
        symbology: BarcodeSymbology.ean13,
        data: '590123412345',
      ),
    ]);
    // 10 mm = 80 dots for 95 modules -> < 2 dots/module (EAN min, p.53)
    expect(planner.decide(doc).single.reason, 'too_dense_for_native');
  });

  test('full raster mode and "hybrid not smaller" fallback', () {
    final doc = docOf([TextElement(c('t', 0, 0, 3000, 400), text: 'X')]);
    final full = PrintPlanner(printer: tlp(203), profile: media(), mode: PlanMode.fullRaster);
    expect(full.decide(doc).single.reason, 'full_raster');
    final big = docOf([ImageElement(c('i', 0, 0, 5000, 2500), assetId: 'a')]);
    expect(planner.decide(big).single.reason, 'image');
    final both = docOf([
      ImageElement(c('i', 0, 0, 5000, 2500), assetId: 'a'),
      TextElement(c('t', 100, 100, 3000, 400), text: 'X'),
    ]);
    expect(planner.decide(both).map((d) => d.path).toSet(), {ElementPath.raster});
  });

  test('label wider than the head and image buffer limits are clear errors', () {
    final wide = docOf([], w: 11000);
    expect(
      () => planner.decide(wide),
      throwsA(isA<PlanningException>().having((e) => e.code, 'code', 'label.too_wide')),
    );
    final long = PrintPlanner(printer: tlp(203), profile: media(w: 10400, h: 32000));
    expect(
      () => long.decide(docOf([], w: 10400, h: 32000)),
      throwsA(isA<PlanningException>().having((e) => e.code, 'code', 'memory.image_buffer')),
    );
    final more = PrintPlanner(
      printer: tlp(203),
      profile: media(w: 10400, h: 32000),
      memoryBytes: 512 * 1024,
    );
    expect(more.decide(docOf([], w: 10400, h: 32000)), isEmpty);
  });

  test('assemble: blocks cropped to element bounds, offsets applied, path hybrid', () async {
    final doc = docOf([
      TextElement(c('latin', 200, 200, 2000, 400), text: 'SALE'),
      QrElement(c('q', 3500, 500, 1000, 1000), data: 'x'),
    ]);
    final p = PrintPlanner(printer: tlp(203), profile: media(dx: 8, dy: -4));
    final r = BoxRasterizer();
    final plan = await p.plan(doc, r);
    expect(r.lastOnly, {'q'});
    expect(plan.path, PrintPath.hybrid);
    final text = plan.items.whereType<NativeText>().single;
    expect(text.x, greaterThanOrEqualTo(16 + 8));
    final block = plan.items.whereType<RasterBlock>().single;
    expect(block.bitmap.width % 8, 0);
    expect(block.x, frameBounds(doc.elements[1].frame, 203, pad: 2).x + 8);
    expect(plan.gwPayloadBytes, block.bitmap.bits.length);
    expect(plan.imageBufferBytes, 50 * 200); // 400 dots / 8 x 200 dots
  });

  test('assemble without any raster element never calls the rasterizer', () async {
    final r = BoxRasterizer();
    final plan = await planner.plan(docOf([TextElement(c('t', 0, 0, 3000, 400), text: 'X')]), r);
    expect(r.calls, 0);
    expect(plan.path, PrintPath.native);
  });

  test('rect, filled rect and straight lines are native; rounded rect is not', () {
    final doc = docOf([
      RectElement(c('box', 100, 100, 1000, 500)),
      RectElement(c('fill', 1300, 100, 500, 500, style: const ElementStyle(fillColor: 0xFF000000))),
      LineElement(c('hl', 100, 1000, 2000, 0)),
      LineElement(c('vl', 3000, 1000, 0, 800)),
      LineElement(c('dl', 3500, 1000, 500, 500)),
      RectElement(c('round', 100, 1500, 1000, 500), cornerRadius: 100),
    ]);
    final d = byId(planner.decide(doc));
    expect(d['box']!.reason, 'rect');
    expect(d['fill']!.reason, 'filled_rect');
    expect(d['hl']!.reason, 'h_line');
    expect(d['vl']!.reason, 'v_line');
    expect(d['dl']!.reason, 'diagonal_line');
    expect(d['round']!.reason, 'rounded');
  });

  test('a border box around a bitmap stays native (only its edges count)', () {
    final doc = docOf([
      RectElement(c('border', 0, 0, 5000, 2500)),
      QrElement(c('q', 2000, 700, 1000, 1000), data: 'x'),
    ]);
    final d = byId(planner.decide(doc));
    expect(d['border']!.path, ElementPath.native);
    expect(d['q']!.path, ElementPath.raster);
  });
}
