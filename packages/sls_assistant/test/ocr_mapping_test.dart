import 'package:sls_assistant/sls_assistant.dart';
import 'package:sls_core/sls_core.dart';
import 'package:test/test.dart';

/// A photo of a shelf tag: product name (large), weight, price, and an
/// EAN-13 with its digits printed underneath.
const tag = OcrScan(
  imageWidth: 1000,
  imageHeight: 600,
  blocks: [
    OcrTextBlock('Fresh  Whole Milk', OcrRect(100, 50, 600, 80), lineHeight: 80),
    OcrTextBlock('1 L', OcrRect(100, 150, 120, 40), lineHeight: 40),
    OcrTextBlock('SAR 5.50', OcrRect(600, 150, 250, 60), lineHeight: 60),
    OcrTextBlock('6281007031233', OcrRect(150, 520, 400, 30), lineHeight: 30),
    OcrTextBlock('|', OcrRect(900, 10, 5, 20), lineHeight: 20),
  ],
  codes: [OcrCode('6281007031233', OcrCodeFormat.ean13, OcrRect(150, 300, 400, 250))],
);

T el<T extends LabelElement>(LabelDocument d, String name) =>
    d.elements.whereType<T>().firstWhere((e) => e.name == name);

void main() {
  test('shelf tag: name, price, other text and bar code with product-field names', () {
    final r = mapOcrToLabel(tag, id: 'x', widthHmm: 5000, heightHmm: 3000);
    expect(r.texts, 3);
    expect(r.codes, 1);
    expect(r.skipped, 2, reason: 'the "|" noise and the digits under the bar code');
    final d = r.document;
    expect(d.canvas.width, 5000);
    expect(el<TextElement>(d, 'اسم').text, 'Fresh Whole Milk');
    expect(el<TextElement>(d, 'اسم').style.bold, isTrue);
    expect(el<TextElement>(d, 'سعر').text, 'SAR 5.50');
    expect(el<TextElement>(d, 'نص 1').text, '1 L');
    final code = el<BarcodeElement>(d, 'باركود');
    expect(code.symbology, BarcodeSymbology.ean13);
    expect(code.data, '6281007031233');
  });

  test('layout follows the photo and stays inside the margins', () {
    final d = mapOcrToLabel(tag, id: 'x', widthHmm: 5000, heightHmm: 3000).document;
    for (final e in d.elements) {
      expect(e.frame.x, greaterThanOrEqualTo(0));
      expect(e.frame.y, greaterThanOrEqualTo(0));
      expect(e.frame.x + e.frame.width, lessThanOrEqualTo(5000), reason: e.name);
      expect(e.frame.y + e.frame.height, lessThanOrEqualTo(3000), reason: e.name);
    }
    final name = el<TextElement>(d, 'اسم'), price = el<TextElement>(d, 'سعر');
    final code = el<BarcodeElement>(d, 'باركود');
    expect(name.frame.y, lessThan(code.frame.y), reason: 'name above the bar code');
    expect(price.frame.x, greaterThan(name.frame.x), reason: 'price to the right');
    expect(name.style.fontSizePt, greaterThan(price.style.fontSizePt));
  });

  test('font size scales with the label', () {
    double size(int w, int h) => el<TextElement>(
      mapOcrToLabel(tag, id: 'x', widthHmm: w, heightHmm: h).document,
      'اسم',
    ).style.fontSizePt;
    expect(size(10000, 6000), greaterThan(size(5000, 3000)));
    expect(size(3000, 1500), greaterThanOrEqualTo(5));
  });

  test('printed GTIN digits become a bar code when no code was detected', () {
    const scan = OcrScan(
      imageWidth: 800,
      imageHeight: 400,
      blocks: [
        OcrTextBlock('Dates 500g', OcrRect(50, 40, 400, 60), lineHeight: 60),
        OcrTextBlock('4006381333931', OcrRect(50, 300, 300, 30), lineHeight: 30),
        OcrTextBlock('4006381333932', OcrRect(400, 300, 300, 30), lineHeight: 30),
      ],
    );
    final r = mapOcrToLabel(scan, id: 'x', widthHmm: 5000, heightHmm: 3000);
    final code = el<BarcodeElement>(r.document, 'باركود');
    expect(code.data, '4006381333931');
    expect(
      r.document.elements.whereType<BarcodeElement>(),
      hasLength(1),
      reason: 'a wrong check digit stays text',
    );
    expect(r.texts, 2);
  });

  test('QR codes are square; unsupported data is skipped', () {
    const scan = OcrScan(
      imageWidth: 500,
      imageHeight: 500,
      codes: [
        OcrCode('https://example.com/p/1', OcrCodeFormat.qr, OcrRect(10, 10, 200, 180)),
        OcrCode('١٢٣', OcrCodeFormat.other, OcrRect(300, 300, 100, 50)),
        OcrCode('ABC-123', OcrCodeFormat.code39, OcrRect(10, 300, 200, 80)),
      ],
    );
    final r = mapOcrToLabel(scan, id: 'x', widthHmm: 4000, heightHmm: 4000);
    final q = r.document.elements.whereType<QrElement>().single;
    expect(q.frame.width, q.frame.height);
    expect(
      r.document.elements.whereType<BarcodeElement>().single.symbology,
      BarcodeSymbology.code39,
    );
    expect(r.skipped, 1);
  });

  test('empty photo gives an empty design of the chosen size', () {
    final r = mapOcrToLabel(
      const OcrScan(imageWidth: 100, imageHeight: 100),
      id: 'e',
      widthHmm: 4000,
      heightHmm: 2500,
    );
    expect(r.isEmpty, isTrue);
    expect(r.document.elements, isEmpty);
    expect(r.document.canvas.height, 2500);
  });

  test('the result validates and round-trips through the document codec', () {
    final d = mapOcrToLabel(tag, id: 'x', widthHmm: 5000, heightHmm: 3000).document;
    const codec = DocumentCodec();
    expect(codec.decode(codec.encode(d)).elements.length, d.elements.length);
  });
}
