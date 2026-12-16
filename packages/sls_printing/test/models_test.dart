import 'package:sls_core/sls_core.dart';
import 'package:sls_printing/sls_printing.dart';
import 'package:test/test.dart';

PrinterInfo tlp2844() => PrinterInfo(
  id: 'p1',
  displayName: 'Zebra TLP 2844',
  model: 'TLP 2844',
  language: PrinterLanguage.epl2,
  transport: TransportKind.usb,
  dpi: 203,
  maxWidthDots: 832,
);

PrinterProfile profile({int w = 5000}) =>
    PrinterProfile(id: 'pp', printerId: 'p1', name: '50x25', widthHmm: w, heightHmm: 2500);

LabelDocument doc(int w) => LabelDocument(
  id: 'd',
  name: 'n',
  canvas: LabelCanvas(width: w, height: 2500),
);

void main() {
  test('TLP 2844 max width is 104 mm', () {
    expect(tlp2844().maxWidthHmm, 10410); // 832 dots @203dpi = 104.1 mm
  });
  test('printer/profile validation', () {
    expect(
      () => PrinterInfo(
        id: '',
        displayName: 'x',
        model: 'm',
        language: PrinterLanguage.zpl,
        transport: TransportKind.tcp,
        dpi: 203,
        maxWidthDots: 832,
      ),
      throwsArgumentError,
    );
    expect(
      () => PrinterProfile(
        id: 'a',
        printerId: 'p',
        name: 'n',
        widthHmm: 5000,
        heightHmm: 2500,
        density: 16,
      ),
      throwsRangeError,
    );
    expect(
      () => PrinterProfile(id: 'a', printerId: 'p', name: 'n', widthHmm: 50, heightHmm: 2500),
      throwsArgumentError,
    );
  });
  test('profile json round trip and rejection', () {
    final p = profile();
    expect(PrinterProfile.fromJson(p.toJson()).toJson(), p.toJson());
    expect(() => PrinterProfile.fromJson({...p.toJson(), 'media': 'laser'}), throwsFormatException);
    expect(() => PrinterProfile.fromJson({...p.toJson(), 'density': '8'}), throwsFormatException);
  });
  test('print request preflight', () {
    final ok = PrintRequest(document: doc(5000), printer: tlp2844(), profile: profile());
    expect(ok.preflight(), isEmpty);
    expect(ok.labelCount, 1);
    final wide = PrintRequest(document: doc(12000), printer: tlp2844(), profile: profile(w: 12000));
    expect(wide.preflight(), contains('label.too_wide'));
    final media = PrintRequest(document: doc(8000), printer: tlp2844(), profile: profile());
    expect(media.preflight(), contains('label.wider_than_media'));
    final batch = PrintRequest(
      document: doc(5000),
      printer: tlp2844(),
      profile: profile(),
      records: [{}, {}],
      copies: 3,
    );
    expect(batch.labelCount, 6);
    expect(
      () => PrintRequest(document: doc(5000), printer: tlp2844(), profile: profile(), copies: 0),
      throwsRangeError,
    );
  });
  test('mono bitmap packing', () {
    final b = MonoBitmap(10, 2);
    expect(b.bytesPerRow, 2);
    b.setPixel(0, 0, true);
    b.setPixel(9, 1, true);
    expect(b.bits[0], 0x80);
    expect(b.bits[3], 0x40);
    expect(b.getPixel(9, 1), isTrue);
    b.setPixel(9, 1, false);
    expect(b.getPixel(9, 1), isFalse);
    expect(() => b.getPixel(10, 0), throwsRangeError);
    expect(() => MonoBitmap(0, 1), throwsArgumentError);
  });
}
