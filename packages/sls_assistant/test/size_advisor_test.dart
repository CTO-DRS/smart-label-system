import 'package:sls_assistant/sls_assistant.dart';
import 'package:sls_core/sls_core.dart';
import 'package:sls_printing/sls_printing.dart';
import 'package:test/test.dart';

LabelStockPreset stock(int w, int h) =>
    LabelStockPreset(id: 's_${w}x$h', name: '$w×$h', widthHmm: w, heightHmm: h);

/// The built-in stocks (assets/printing/presets.json), as hmm.
final stocks = [
  stock(5000, 2500), stock(4000, 3000), stock(5800, 4000), stock(3000, 2000), //
  stock(3800, 2500), stock(10000, 5000), stock(10000, 15000),
];

ElementCommon c(String id, int x, int y, int w, int h, {double pt = 12, String? name}) =>
    ElementCommon(
      id: id,
      name: name,
      frame: Frame(x: x, y: y, width: w, height: h),
      style: ElementStyle(fontSizePt: pt),
    );

LabelDocument doc(List<LabelElement> els, {int w = 10000, int h = 5000}) => LabelDocument(
  id: 'd',
  name: 'n',
  canvas: LabelCanvas(width: w, height: h),
  elements: els,
);

void main() {
  test('text limit: Arabic 7 pt, Latin 5 pt at 203 dpi; dots rule wins at low dpi', () {
    final d = doc([
      TextElement(c('ar', 0, 0, 4000, 800, pt: 14), text: 'حليب'),
      TextElement(c('en', 0, 1000, 4000, 800, pt: 20), text: 'Milk'),
    ]);
    final l = {for (final x in LabelSizeAdvisor.limits(d, 203)) x.elementId: x};
    expect(l['ar']!.need, 7);
    expect(l['ar']!.minScale, closeTo(0.5, 1e-9));
    expect(l['en']!.minScale, closeTo(0.25, 1e-9));
    final low = {for (final x in LabelSizeAdvisor.limits(d, 150)) x.elementId: x};
    expect(low['ar']!.need, closeTo(19 * 72 / 150, 1e-9), reason: '9.1 pt > 7 pt at 150 dpi');
  });

  test('bar code limit uses the minimum module rounded up to whole dots', () {
    final d = doc([
      BarcodeElement(
        c('b', 0, 0, 6000, 2000),
        symbology: BarcodeSymbology.ean13,
        data: '590123412345',
      ),
    ]);
    final w = LabelSizeAdvisor.limits(
      d,
      203,
    ).firstWhere((x) => x.kind == SizeLimitKind.barcodeWidth);
    // EAN-13 = 95 modules; 0.26 mm → 3 dots at 203 dpi → 285 dots = 35.66 mm.
    expect(w.need, closeTo(285 * 2540 / 203, 1e-6));
    final at300 = LabelSizeAdvisor.limits(
      d,
      300,
    ).firstWhere((x) => x.kind == SizeLimitKind.barcodeWidth);
    expect(at300.need, lessThan(w.need), reason: '4 dots at 300 dpi = 0.34 mm');
  });

  test('picks the smallest stock that keeps the design readable', () {
    // 100×50 design, 14 pt Arabic → can shrink to 0.5 → 50×25 fits exactly.
    final d = doc([
      TextElement(c('t', 500, 500, 9000, 2000, pt: 14, name: 'الاسم'), text: 'تمر سكري'),
    ]);
    final s = LabelSizeAdvisor.suggest(d, dpi: 203, headWidthHmm: 10400, stocks: stocks);
    expect(s.stock!.id, 's_5000x2500');
    expect(s.scale, 0.5);
    expect(s.isCurrent, isFalse);
    expect(s.reason, contains('أصغر مقاس'));
    expect(s.reason, contains('«الاسم»'));
    expect(s.reason, contains('7.0 نقطة طباعية'));
  });

  test('head width filters stocks; a wide-only fit reports none', () {
    final d = doc([TextElement(c('t', 0, 0, 10000, 5000, pt: 7), text: 'أ')]);
    final s = LabelSizeAdvisor.suggest(d, dpi: 203, headWidthHmm: 5600, stocks: stocks);
    expect(s.skippedTooWide, 3);
    expect(s.stock, isNull, reason: 'needs 100×50 mm, head is 56 mm');
    expect(s.reason, contains('لا يتسع أي مقاس'));
    expect(s.reason, contains('\u2066100.0 × 50.0\u2069'));
  });

  test('already the best size', () {
    final d = doc([TextElement(c('t', 0, 0, 3000, 2000, pt: 7), text: 'أرز')], w: 3000, h: 2000);
    final s = LabelSizeAdvisor.suggest(d, dpi: 203, headWidthHmm: 10400, stocks: stocks);
    expect((s.stock!.id, s.isCurrent), ('s_3000x2000', true));
    expect(s.reason, startsWith('المقاس الحالي'));
  });

  test('QR needs 3 dots per module', () {
    final d = doc([QrElement(c('q', 0, 0, 4000, 4000), data: 'https://example.com/p/1')]);
    final l = LabelSizeAdvisor.limits(d, 203).single;
    final size = encodeQr('https://example.com/p/1', QrErrorCorrection.m).size;
    expect(l.need, closeTo(size * 3 * 2540 / 203, 1e-6));
  });

  test('apply scales frames, fonts, strokes and centres on the new stock', () {
    final d = doc([
      TextElement(c('t', 1000, 1000, 4000, 1000, pt: 14), text: 'تمر'),
      const RectElement(
        ElementCommon(
          id: 'r',
          frame: Frame(x: 0, y: 0, width: 10000, height: 5000),
          style: ElementStyle(strokeWidth: 40),
        ),
        cornerRadius: 200,
      ),
    ]);
    final out = LabelSizeAdvisor.apply(d, 4000, 3000); // s = 0.4, 10 mm spare height
    expect((out.canvas.width, out.canvas.height), (4000, 3000));
    final t = out.elementById('t')!;
    expect((t.frame.x, t.frame.y, t.frame.width), (400, 900, 1600));
    expect(t.style.fontSizePt, 5.5, reason: '14 × 0.4 = 5.6 → 0.5 steps');
    final r = out.elementById('r')! as RectElement;
    expect((r.frame.y, r.frame.height, r.style.strokeWidth, r.cornerRadius), (500, 2000, 16, 80));
  });
}
