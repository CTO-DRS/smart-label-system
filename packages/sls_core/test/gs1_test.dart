import 'package:sls_core/sls_core.dart';
import 'package:test/test.dart';

final today = DateTime(2026, 12, 18);

void main() {
  group('GS1 element strings', () {
    test('GTIN-14 check digit (GS1 example 09501101530003)', () {
      expect(gtinCheckDigit('0950110153000'), 3);
      expect(gs1DataError('(01)09501101530003'), isNull);
      expect(gs1DataError('(01)09501101530004'), 'check_digit');
      expect(gs1DataError('(01)0950110153000'), 'length');
      expect(gtin14('6281007031233'), '06281007031233');
      expect(gtin14('6281007031234'), isNull);
    });

    test('bracketed parse, segments and transmitted form', () {
      final m = Gs1Message.parseBracketed(
        '(01)09501101530003(17)271231(10)AB-12(21)S1',
        today: today,
      );
      expect(m.elements.map((e) => e.ai.ai), ['01', '17', '10', '21']);
      // (10) is not of predefined length: FNC1 after it, none at the end.
      expect(m.segments, ['01095011015300031727123110AB-12', '21S1']);
      expect(m.transmitted, '01095011015300031727123110AB-12\x1D21S1');
      expect(m.bracketed, '(01)09501101530003(17)271231(10)AB-12(21)S1');
      expect(m.valueOf('17'), '271231');
    });

    test('predefined-length AIs take no separator (§7.8.6.1 example)', () {
      // GTIN 95012345678903 with net weight 4.00 kg in one symbol.
      final m = Gs1Message.parseBracketed('(01)95012345678903(3102)000400');
      expect(m.segments, ['01950123456789033102000400']);
    });

    test('392n price is variable length: separator when not last', () {
      final m = Gs1Message.parseBracketed('(3922)1299(10)L1');
      expect(m.segments, ['39221299', '10L1']);
      expect(m.elements.first.ai.decimals, 2);
    });

    test('scanner output parses back (]C1 / ]d2 and GS)', () {
      final a = Gs1Message.parseTransmitted(']C101095011015300031727123110AB-12\x1D21S1', today: today);
      expect(a.bracketed, '(01)09501101530003(17)271231(10)AB-12(21)S1');
      final b = Gs1Message.parseTransmitted(']d2010628100703123331030012503922999', today: today);
      expect(b.valueOf('3103'), '001250');
      expect(b.valueOf('3922'), '999');
    });

    test('errors', () {
      expect(gs1DataError(''), 'empty');
      expect(gs1DataError('0109501101530003'), 'syntax');
      expect(gs1DataError('(99)ABC'), 'ai_unknown');
      expect(gs1DataError('(10)'), 'length');
      expect(gs1DataError('(10)${'A' * 21}'), 'length');
      expect(gs1DataError('(10)AB#1'), 'charset'); // '#' is not in set 82
      expect(gs1DataError('(21)صنف'), 'charset');
      expect(gs1DataError('(17)271331'), 'date');
      expect(gs1DataError('(17)270230'), 'date');
      expect(gs1DataError('(3103)12A456'), 'charset');
      expect(gs1DataError('(10)A(10)B'), 'duplicate');
    });

    test('character set 82 accepts its punctuation', () {
      expect(gs1DataError('(10)!"%&\'*+,-./:;<=>?_az'), isNull);
      // Known limit of the bracketed storage form: no ( ) inside values.
      expect(gs1DataError('(10)A(B)'), isNotNull);
      expect(Gs1Message.parseTransmitted('10A(B)').valueOf('10'), 'A(B)');
    });
  });

  group('GS1 dates', () {
    test('century window §7.12 (−49 … +50 years)', () {
      expect(gs1Year(27, today), 2027);
      expect(gs1Year(76, today), 2076); // +50
      expect(gs1Year(77, today), 1977); // +51 → previous century
      expect(gs1Year(0, DateTime(2051, 1, 1)), 2100); // −51 → next century
    });

    test('DD = 00 is the last day of the month, leap years included', () {
      expect(gs1DateToCalendar('130200', today: DateTime(2020)), DateTime(2013, 2, 28));
      expect(gs1DateToCalendar('160200', today: DateTime(2020)), DateTime(2016, 2, 29));
      expect(gs1DateToCalendar('271231', today: today), DateTime(2027, 12, 31));
      expect(gs1DateToCalendar('270229', today: today), isNull);
    });

    test('calendar → YYMMDD, refuses dates outside the window', () {
      expect(calendarToGs1Date(DateTime(2027, 6, 30), today: today), '270630');
      expect(calendarToGs1Date(DateTime(2027, 6, 30), today: today, dayZero: true), '270600');
      expect(() => calendarToGs1Date(DateTime(1960, 1, 1), today: today), throwsRangeError);
    });
  });

  group('variable measure (prefix 20–29)', () {
    test('price check digit: GenSpecs Table 7-15 and Table 7-17 examples', () {
      expect(priceFieldCheckDigit('2875'), 9);
      expect(priceFieldCheckDigit('14685'), 6);
    });

    const weight = VariableMeasureLayout(
      prefix: '21',
      itemDigits: 5,
      kind: VmValueKind.weight,
      valueDigits: 5,
      decimals: 3,
    );
    const pricePcd = VariableMeasureLayout(
      prefix: '22',
      itemDigits: 4,
      kind: VmValueKind.price,
      valueDigits: 5,
      decimals: 2,
      priceCheckDigit: true,
    );

    test('layout must add up to 12 data digits', () {
      expect(weight.error, isNull);
      expect(pricePcd.error, isNull);
      expect(
        const VariableMeasureLayout(
          prefix: '20',
          itemDigits: 5,
          kind: VmValueKind.price,
          valueDigits: 4,
          decimals: 2,
        ).error,
        'digits',
      );
      expect(
        const VariableMeasureLayout(
          prefix: '30',
          itemDigits: 5,
          kind: VmValueKind.price,
          valueDigits: 5,
          decimals: 2,
        ).error,
        'prefix',
      );
    });

    test('encode/decode weight (1.250 kg) with a valid EAN-13', () {
      final code = weight.encode('12345', 1250);
      expect(code.substring(0, 12), '211234501250');
      expect(barcodeDataError(BarcodeSymbology.ean13, code), isNull);
      expect(weight.decode(code), (itemCode: '12345', value: 1250));
      expect(weight.decode('${code.substring(0, 12)}${(int.parse(code[12]) + 1) % 10}'), isNull);
    });

    test('encode/decode price with the price check digit', () {
      final code = pricePcd.encode('0042', 14685);
      expect(code.substring(0, 12), '220042614685');
      expect(pricePcd.decode(code)?.value, 14685);
      // A wrong price check digit is refused even with a correct EAN digit.
      const bad = '220042714685';
      expect(pricePcd.decode('$bad${gtinCheckDigit(bad)}'), isNull);
    });

    test('value too long, wrong item length', () {
      expect(() => weight.encode('12345', 123456), throwsArgumentError);
      expect(() => weight.encode('1234', 1), throwsArgumentError);
    });

    test('price = weight × unit price, half up, SAR formatting', () {
      expect(priceForWeight(1250, 3999), 4999); // 1.250 kg × 39.99 = 49.9875
      expect(priceForWeight(333, 1000), 333);
      expect(priceForWeight(1, 500), 1); // 0.5 halala rounds up
      expect(formatSar(4999), '49.99 ر.س');
      expect(formatSar(5, arabicSymbol: false), '0.05 SAR');
    });

    test('layout JSON round trip', () {
      expect(VariableMeasureLayout.fromJson(pricePcd.toJson())?.toJson(), pricePcd.toJson());
      expect(VariableMeasureLayout.fromJson(const {'prefix': 1}), isNull);
    });
  });

  test('H-10: EAN/UPC check digits are computed and wrong ones refused', () {
    expect(gtinCheckDigit('590123412345'), 7);
    expect(gtinCheckDigit('03600029145'), 2);
    expect(gtinCheckDigit('9638507'), 4);
    expect(barcodeDataError(BarcodeSymbology.ean13, '5901234123457'), isNull);
    expect(barcodeDataError(BarcodeSymbology.ean13, '5901234123458'), 'check_digit');
    expect(barcodeDataError(BarcodeSymbology.upca, '036000291453'), 'check_digit');
    expect(barcodeDataError(BarcodeSymbology.ean8, '96385075'), 'check_digit');
  });

  test('QrElement GS1 DataMatrix round-trips and old JSON stays QR', () {
    final e = QrElement(
      const ElementCommon(id: 'q', frame: Frame(x: 0, y: 0, width: 1000, height: 1000)),
      data: '(01)09501101530003',
      symbology: MatrixSymbology.gs1DataMatrix,
    );
    expect(e.propsJson()['sym'], 'gs1DataMatrix');
    expect(const QrElement(
      ElementCommon(id: 'q', frame: Frame(x: 0, y: 0, width: 10, height: 10)),
      data: 'x',
    ).propsJson().containsKey('sym'), isFalse);
  });
}
