import 'package:sls_core/sls_core.dart';
import 'package:test/test.dart';

import 'fixtures.dart';

List<String> codes(LabelDocument d, {Set<String>? assets}) => validateDocument(
  d,
  knownAssets: assets,
).where((i) => i.severity == Severity.error).map((i) => i.code).toList();

LabelDocument withEl(LabelElement e) =>
    sampleDoc().copyWith(elements: [...sampleDoc().elements, e]);

void main() {
  test('sample document is valid', () {
    expect(codes(sampleDoc()), isEmpty);
    expect(() => ensureValid(sampleDoc()), returnsNormally);
  });
  test('canvas limits', () {
    final d = sampleDoc().copyWith(canvas: const LabelCanvas(width: 50, height: 2500));
    expect(codes(d), contains('canvas.width.range'));
    final d2 = sampleDoc().copyWith(canvas: const LabelCanvas(width: 5000, height: 300000));
    expect(codes(d2), contains('canvas.height.range'));
  });
  test('duplicate ids, negative and zero sizes', () {
    expect(codes(withEl(TextElement(common('t1'), text: 'dup'))), contains('element.id.invalid'));
    expect(codes(withEl(RectElement(common('n', w: -1)))), contains('element.size.negative'));
    expect(codes(withEl(RectElement(common('n', h: 0)))), contains('element.size.zero'));
    expect(codes(withEl(LineElement(common('n', w: 0, h: 0)))), contains('element.size.zero'));
    expect(codes(withEl(LineElement(common('n', w: 0, h: 300)))), isEmpty);
  });
  test('unknown group, bad binding field, font range', () {
    expect(
      codes(withEl(RectElement(common('n', group: 'ghost')))),
      contains('element.group.unknown'),
    );
    expect(
      codes(
        withEl(
          TextElement(
            common('n', binding: const DataBinding(field: '1bad field')),
            text: '',
          ),
        ),
      ),
      contains('binding.field.invalid'),
    );
    expect(
      codes(
        withEl(
          TextElement(
            common('n', binding: const DataBinding(field: 'السعر')),
            text: '',
          ),
        ),
      ),
      isEmpty,
    );
    final big = const TextElement(
      ElementCommon(
        id: 'n',
        frame: Frame(x: 0, y: 0, width: 10, height: 10),
        style: ElementStyle(fontSizePt: 1000),
      ),
      text: 'x',
    );
    expect(codes(withEl(big)), contains('style.font.range'));
  });
  test('far away element is error, slightly outside is warning only', () {
    expect(codes(withEl(RectElement(common('n', x: 900000)))), contains('element.position.range'));
    final issues = validateDocument(withEl(RectElement(common('n', x: 6000))));
    expect(
      issues.any((i) => i.code == 'element.outside_canvas' && i.severity == Severity.warning),
      isTrue,
    );
  });
  test('barcode rules', () {
    expect(barcodeDataError(BarcodeSymbology.ean13, '628100703123'), isNull);
    expect(barcodeDataError(BarcodeSymbology.ean13, '6281007031233'), isNull);
    expect(barcodeDataError(BarcodeSymbology.ean13, '6281007031234'), 'check_digit');
    expect(barcodeDataError(BarcodeSymbology.ean13, '62810'), 'length');
    expect(barcodeDataError(BarcodeSymbology.ean8, '9638507'), isNull);
    expect(barcodeDataError(BarcodeSymbology.ean8, '96385074'), isNull);
    expect(barcodeDataError(BarcodeSymbology.upca, '03600029145'), isNull);
    expect(barcodeDataError(BarcodeSymbology.upca, '036000291452'), isNull);
    expect(barcodeDataError(BarcodeSymbology.code39, 'ABC-123'), isNull);
    expect(barcodeDataError(BarcodeSymbology.code39, 'abc'), 'charset');
    expect(barcodeDataError(BarcodeSymbology.code128, 'Hello 123'), isNull);
    expect(barcodeDataError(BarcodeSymbology.code128, 'حليب'), 'charset');
    expect(barcodeDataError(BarcodeSymbology.code128, ''), 'empty');
    expect(gtinCheckDigit('400638133393'), 1);
    final bad = BarcodeElement(common('n'), symbology: BarcodeSymbology.ean13, data: '123');
    expect(codes(withEl(bad)), contains('barcode.data.length'));
    final bound = BarcodeElement(
      common('n', binding: const DataBinding(field: 'sku')),
      symbology: BarcodeSymbology.ean13,
      data: '',
    );
    expect(codes(withEl(bound)), isEmpty);
  });
  test('qr and image asset rules', () {
    expect(codes(withEl(QrElement(common('n'), data: ''))), contains('qr.data.empty'));
    expect(codes(withEl(QrElement(common('n'), data: 'ع' * 1500))), contains('qr.data.too_long'));
    expect(
      codes(withEl(ImageElement(common('n'), assetId: 'not-a-hash'))),
      contains('image.asset.invalid'),
    );
    final img = ImageElement(common('n'), assetId: 'a' * 64);
    expect(codes(withEl(img)), isEmpty);
    expect(codes(withEl(img), assets: {}), contains('image.asset.missing'));
  });
  test('ensureValid throws with issues', () {
    final d = sampleDoc().copyWith(name: '  ');
    expect(
      () => ensureValid(d),
      throwsA(
        isA<DocumentValidationException>().having(
          (e) => e.issues.first.code,
          'code',
          'doc.name.empty',
        ),
      ),
    );
  });
}
