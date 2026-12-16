import 'package:sls_assistant/sls_assistant.dart';
import 'package:sls_core/sls_core.dart';
import 'package:test/test.dart';

final now = DateTime(2026, 12, 16);

ElementCommon c(
  String id,
  int x,
  int y,
  int w,
  int h, {
  ElementStyle style = ElementStyle.defaults,
  DataBinding? b,
}) => ElementCommon(
  id: id,
  frame: Frame(x: x, y: y, width: w, height: h),
  style: style,
  binding: b,
);

LabelDocument doc(List<LabelElement> els, {int w = 5000, int h = 2500}) => LabelDocument(
  id: 'd',
  name: 'd',
  canvas: LabelCanvas(width: w, height: h),
  elements: els,
);

Set<String> codes(LabelDocument d, {Map<String, Object?>? rec}) => {
  for (final s in DesignAdvisor.review(d, record: rec ?? const {}, now: now)) s.code,
};

Suggestion find(LabelDocument d, String code) =>
    DesignAdvisor.review(d, record: const {}, now: now).firstWhere((s) => s.code == code);

void main() {
  test('every code has Arabic and English text', () {
    for (final code in adviceCodes) {
      final s = Suggestion(code, AdviceLevel.info);
      expect(adviceMessage(s), isNot(code));
      expect(adviceMessage(s, arabic: false), isNot(code));
    }
    expect(
      adviceMessage(
        const Suggestion('label.too_wide', AdviceLevel.error, params: {'max': '104.0'}),
      ),
      contains('104.0'),
    );
  });

  test('label size sanity: too wide, memory, tiny', () {
    expect(codes(doc([], w: 11000)), contains('label.too_wide'));
    expect(codes(doc([], w: 10000, h: 35000)), containsAll(['label.memory', 'label.huge']));
    expect(codes(doc([], w: 800, h: 800)), contains('label.tiny'));
  });

  test('outside element → error with auto-fit into safe area', () {
    final d = doc([RectElement(c('r', 4500, 2000, 1000, 1000), cornerRadius: 0)]);
    final s = find(d, 'element.outside');
    expect(s.level, AdviceLevel.error);
    final f = s.fix!(d).elementById('r')!.frame;
    expect(f.x + f.width, lessThanOrEqualTo(4900));
    expect(f.y + f.height, lessThanOrEqualTo(2400));
  });

  test('text overflow with fix that shrinks the font; template text kept', () {
    final d = doc([
      TextElement(
        c('t', 200, 200, 2500, 400, style: const ElementStyle(fontSizePt: 14)),
        text: '{{name}}',
        maxLines: 1,
      ),
    ]);
    final rec = {'name': 'منتج طويل الاسم جداً للتجربة'};
    final s = DesignAdvisor.review(
      d,
      record: rec,
      now: now,
    ).firstWhere((x) => x.code == 'text.overflow');
    final fixed = s.fix!(d).elementById('t')! as TextElement;
    expect(fixed.style.fontSizePt, lessThan(14));
    expect(fixed.text, '{{name}}');
  });

  test('small Arabic text, LTR, unknown font, raster info', () {
    final d = doc([
      TextElement(
        c(
          'a',
          200,
          200,
          3000,
          800,
          style: const ElementStyle(
            fontSizePt: 6,
            direction: TextDir.ltr,
            fontFamily: 'Courier New',
          ),
        ),
        text: 'سعر',
      ),
    ]);
    final all = codes(d);
    expect(
      all,
      containsAll(['text.too_small', 'text.arabic_ltr', 'text.arabic_font', 'text.raster']),
    );
    expect(codes(DesignAdvisor.applyAll(d, now: now)), isNot(contains('text.arabic_font')));
  });

  test('light colour and dark-on-dark contrast', () {
    final d = doc([
      RectElement(c('bg', 200, 200, 3000, 1000, style: const ElementStyle(fillColor: 0xFF000000))),
      TextElement(c('t', 300, 300, 2000, 500).copyWith(zIndex: 1), text: 'SALE'),
      TextElement(
        c('l', 300, 1500, 2000, 500, style: const ElementStyle(strokeColor: 0xFFCCCCCC)),
        text: 'x',
      ),
    ]);
    expect(codes(d), containsAll(['contrast.dark_on_dark', 'color.light']));
  });

  test('EAN-13 module width at 203 dpi and quiet zones', () {
    // 95 modules in 20 mm = 159 dots → 1 dot module (0.125 mm) < 0.26 mm.
    final tight = doc([
      BarcodeElement(
        c('b', 50, 200, 2000, 1500),
        symbology: BarcodeSymbology.ean13,
        data: '590123412345',
      ),
    ]);
    final s = find(tight, 'barcode.module_small');
    expect(s.params['dots'], 1);
    expect(codes(tight), contains('barcode.quiet_zone'));
    final widened = s.fix!(tight).elementById('b')!.frame;
    expect(widened.width, greaterThanOrEqualTo(95 * 3 * 2540 ~/ 203));
    final ok = doc([
      BarcodeElement(
        c('b', 600, 200, 3600, 1500),
        symbology: BarcodeSymbology.ean13,
        data: '590123412345',
      ),
    ]);
    expect(codes(ok).where((x) => x.startsWith('barcode')), isEmpty);
  });

  test('bar code that cannot fit, invalid data, short bars', () {
    final d = doc([
      BarcodeElement(
        c('x', 600, 200, 300, 1500),
        symbology: BarcodeSymbology.code128,
        data: 'ABCDEFGHIJ',
      ),
      BarcodeElement(c('y', 600, 1800, 3000, 400), symbology: BarcodeSymbology.ean8, data: '1234'),
      BarcodeElement(
        c('z', 600, 1000, 3800, 400),
        symbology: BarcodeSymbology.code39,
        data: 'A1',
        showText: false,
      ),
    ], h: 3000);
    expect(codes(d), containsAll(['barcode.too_dense', 'barcode.invalid', 'barcode.short']));
  });

  test('QR module size and margin', () {
    final d = doc([
      QrElement(c('q', 20, 20, 400, 400), data: 'https://example.com/product/1234567890'),
    ]);
    expect(codes(d), containsAll(['qr.module_small', 'qr.quiet_zone']));
  });

  test('missing bound field in data is reported', () {
    final d = doc([
      TextElement(
        c('t', 200, 200, 3000, 500, b: const DataBinding(field: 'price')),
        text: '',
      ),
    ]);
    expect(codes(d), contains('binding.sample_missing'));
  });

  test('text metrics: wrapping and fitting size', () {
    const s = ElementStyle(fontSizePt: 10);
    expect(TextMetrics.linesNeeded('aaa bbb', s, 100000), 1);
    expect(TextMetrics.linesNeeded('aaa bbb\nccc', s, 100000), 2);
    expect(
      TextMetrics.fittingSize(
        'long text here',
        s,
        const Frame(x: 0, y: 0, width: 1500, height: 300),
        1,
      ),
      lessThan(10),
    );
  });
}
