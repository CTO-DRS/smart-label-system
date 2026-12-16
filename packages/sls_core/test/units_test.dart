import 'package:sls_core/sls_core.dart';
import 'package:test/test.dart';

void main() {
  group('Hmm', () {
    test('mm/cm conversions are exact integers', () {
      expect(Hmm.fromMm(50).value, 5000);
      expect(Hmm.fromMm(12.345).value, 1235);
      expect(Hmm.fromCm(2.5).value, 2500);
      expect(const Hmm(2540).mm, 25.4);
      expect(const Hmm(1234).um, 12340);
    });
    test('dots at 203 dpi: 104 mm = 832 dots (printer max width)', () {
      expect(Hmm.fromMm(104).toDots(203), 831); // 104mm*203/25.4 = 831.2
      expect(Hmm.fromMm(25.4).toDots(203), 203);
      expect(Hmm.fromMm(1).toDots(300), 12);
      expect(Hmm.fromDots(8, 203).value, 100);
    });
    test('rejects bad dpi and non-finite input', () {
      expect(() => const Hmm(100).toDots(0), throwsRangeError);
      expect(() => Hmm.fromMm(double.nan), throwsArgumentError);
      expect(() => Hmm.fromMm(double.infinity), throwsArgumentError);
    });
    test('arithmetic', () {
      expect((const Hmm(100) + const Hmm(50)).value, 150);
      expect((const Hmm(100) - const Hmm(150)).value, -50);
    });
  });
  group('parseMm / formatMm', () {
    test('parses latin, comma and arabic-indic digits', () {
      expect(parseMm('12.5')!.value, 1250);
      expect(parseMm('12,5')!.value, 1250);
      expect(parseMm('١٢٫٥')!.value, 1250);
      expect(parseMm('۴۰')!.value, 4000);
      expect(parseMm(' 3 ')!.value, 300);
    });
    test('rejects garbage', () {
      expect(parseMm(''), isNull);
      expect(parseMm('abc'), isNull);
      expect(parseMm('1.2.3'), isNull);
      expect(parseMm('NaN'), isNull);
    });
    test('formats trimmed', () {
      expect(formatMm(const Hmm(5000)), '50');
      expect(formatMm(const Hmm(1250)), '12.5');
      expect(formatMm(const Hmm(1234)), '12.34');
      expect(formatMm(const Hmm(-50)), '-0.5');
    });
  });
  test('Dpi.dotsPerMm', () {
    expect(Dpi.dotsPerMm(203), closeTo(7.99, 0.01));
  });
}
