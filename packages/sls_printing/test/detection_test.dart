import 'dart:convert';
import 'dart:io';

import 'package:sls_printing/sls_printing.dart';
import 'package:test/test.dart';

/// The real asset the app ships.
DetectionTable loadTable() => DetectionTable.fromJson(
  jsonDecode(File('../../app/assets/printing/detection.json').readAsStringSync())
      as Map<String, Object?>,
);

void main() {
  final t = loadTable();

  test('globMatch: case-insensitive, whole string, * and ?', () {
    expect(globMatch('ZDesigner*', 'zdesigner GK420d (EPL)'), isTrue);
    expect(globMatch('ZDesigner*', 'My ZDesigner'), isFalse);
    expect(globMatch('*XP-58*', 'Xprinter XP-58IIH'), isTrue);
    expect(globMatch('TSC TTP-24?', 'TSC TTP-244'), isTrue);
    expect(globMatch('TSC TTP-24?', 'TSC TTP-2444'), isFalse);
    expect(globMatch('a*b*c', 'aXXbYYc'), isTrue);
    expect(globMatch('a*b*c', 'aXXbYY'), isFalse);
  });

  group('Windows driver names', () {
    PrinterSuggestion d(String driver, [String? queue]) =>
        t.forWindowsPrinter(queueName: queue ?? driver, driverName: driver);

    test('vendor patterns map to the expected language', () {
      final cases = {
        'ZDesigner TLP 2844': PrinterLanguage.epl2,
        'ZDesigner TLP 2844-Z': PrinterLanguage.zpl,
        'ZDesigner GK420d': PrinterLanguage.zpl,
        'TSC TTP-244 Pro': PrinterLanguage.tspl,
        'TSC TE200': PrinterLanguage.tspl,
        'Xprinter XP-365B': PrinterLanguage.tspl,
        'Xprinter XP-58IIH': PrinterLanguage.escpos,
        'Godex G500': PrinterLanguage.systemDriver,
        'Honeywell PC42t': PrinterLanguage.systemDriver,
        'Datamax-O\'Neil E-4204B': PrinterLanguage.systemDriver,
        'Brother QL-800': PrinterLanguage.systemDriver,
        'DYMO LabelWriter 450': PrinterLanguage.systemDriver,
        'EPSON TM-T20III Receipt': PrinterLanguage.escpos,
        'BIXOLON SRP-350III': PrinterLanguage.escpos,
        'BIXOLON SLP-TX400': PrinterLanguage.systemDriver,
        'Citizen CT-S310II': PrinterLanguage.escpos,
        'SATO CL4NX 203dpi': PrinterLanguage.systemDriver,
      };
      cases.forEach((name, lang) => expect(d(name).language, lang, reason: name));
    });

    test('Brother QL and DYMO go to the system driver with high confidence', () {
      for (final n in ['Brother QL-820NWB', 'DYMO LabelWriter 550']) {
        final s = d(n);
        expect(s.language, PrinterLanguage.systemDriver);
        expect(s.level, ConfidenceLevel.high);
      }
    });

    test('driver name wins over a renamed queue; queue name is a weaker match', () {
      final s = t.forWindowsPrinter(queueName: 'Shelf printer', driverName: 'TSC TE200');
      expect((s.language, s.source), (PrinterLanguage.tspl, 'driver'));
      final q = t.forWindowsPrinter(queueName: 'TSC TE200', driverName: 'Generic / Text Only');
      expect(q.source, 'name');
      expect(q.confidence, lessThan(d('TSC TE200').confidence));
    });

    test('unknown printers fall back to the system driver with low confidence', () {
      final s = d('HP LaserJet Pro M404');
      expect(
        (s.language, s.source, s.level),
        (PrinterLanguage.systemDriver, 'fallback', ConfidenceLevel.low),
      );
      expect(t.forNetwork().language, PrinterLanguage.systemDriver);
    });
  });

  group('USB vendor ids', () {
    test('every required vendor id is in the table', () {
      expect(
        t.knownVendorIds,
        containsAll(<int>[
          0x0a5f, 0x1203, 0x04b8, 0x04f9, 0x0922, 0x0b0b, 0x10ac, 0x067e, //
          0x0828, 0x1d90, 0x2730, 0x1343, 0x1504, 0x0519, 0x0985,
        ]),
      );
    });

    test('vendor defaults and product refinements', () {
      expect(t.forUsb(0x1203).language, PrinterLanguage.tspl);
      expect(t.forUsb(0x0922).language, PrinterLanguage.systemDriver);
      expect(t.forUsb(0x04f9, productName: 'QL-800').language, PrinterLanguage.systemDriver);
      expect(t.forUsb(0x0a5f).language, PrinterLanguage.zpl);
      final tlp = t.forUsb(0x0a5f, productName: 'TLP2844');
      expect((tlp.language, tlp.source), (PrinterLanguage.epl2, 'usb_product'));
      expect(t.forUsb(0x0a5f, productName: 'TLP2844-Z').language, PrinterLanguage.zpl);
      expect(t.forUsb(0x04b8, productName: 'TM-T20III').level, ConfidenceLevel.high);
    });

    test('unknown vendor: product name rules, else fallback', () {
      expect(t.forUsb(0x1fc9, productName: 'Xprinter XP-365B').language, PrinterLanguage.tspl);
      expect(t.forUsb(0x1fc9).source, 'fallback');
    });
  });

  test('every note has an Arabic translation', () {
    final s = t.forWindowsPrinter(queueName: 'Brother QL-800', driverName: 'Brother QL-800');
    expect(s.noteFor('en'), contains('Brother'));
    expect(s.noteFor('ar'), contains('Brother'));
    expect(s.noteFor('ar'), isNot(s.noteFor('en')));
    final raw = File('../../app/assets/printing/detection.json').readAsStringSync();
    expect('"note"'.allMatches(raw).length, '"noteAr"'.allMatches(raw).length);
  });

  test('malformed tables are rejected', () {
    Map<String, Object?> base() => {
      'driverRules': <Object>[],
      'usbVendors': <Object>[],
      'fallback': {'language': 'systemDriver', 'confidence': 0.3},
    };
    expect(DetectionTable.fromJson(base()).knownVendorIds, isEmpty);
    final dup = base()
      ..['usbVendors'] = [
        for (var i = 0; i < 2; i++)
          {'vid': '0a5f', 'vendor': 'Z', 'language': 'zpl', 'confidence': 0.5},
      ];
    expect(() => DetectionTable.fromJson(dup), throwsFormatException);
    final bad = base()
      ..['driverRules'] = [
        {'pattern': 'X*', 'language': 'zpl', 'confidence': 1.5},
      ];
    expect(() => DetectionTable.fromJson(bad), throwsFormatException);
  });
}
