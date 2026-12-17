import 'dart:convert';
import 'dart:io';
import 'dart:math';

import 'package:sls_assistant/sls_assistant.dart';
import 'package:sls_core/sls_core.dart';
import 'package:test/test.dart';

QuestionGraph assetGraph() => QuestionGraph.fromJson(
  (jsonDecode(File('../../app/assets/smart/questions.json').readAsStringSync()) as Map)
      .cast<String, Object?>(),
);

void main() {
  group('QuestionGraph', () {
    test('LocalText falls back between languages', () {
      expect(LocalText.fromJson('x').en, 'x');
      expect(LocalText.fromJson({'en': 'Hi'}).ar, 'Hi');
      expect(const LocalText('أ', 'a').of('ar'), 'أ');
      expect(const LocalText('أ', 'a').of('en'), 'a');
    });

    test('primaryValue picks the branch value of every answer shape', () {
      expect(primaryValue(null), isNull);
      expect(primaryValue('food'), 'food');
      expect(primaryValue(3), '3');
      expect(primaryValue({'type': 'qr', 'value': 'x'}), 'qr');
      expect(primaryValue({'kind': 'expiry'}), 'expiry');
      expect(primaryValue({'amount': '5', 'currency': 'SAR'}), 'SAR');
    });

    test('unknown start or goto is rejected', () {
      expect(() => QuestionGraph('x', const []), throwsFormatException);
      expect(
        () => QuestionGraph.fromJson({
          'start': 'a',
          'questions': [
            {
              'id': 'a',
              'type': 'text',
              'title': 'A',
              'next': [
                {'when': {}, 'goto': 'zz'},
              ],
            },
          ],
        }),
        throwsFormatException,
      );
    });

    test('asset questions.json loads and every path ends', () {
      final g = assetGraph();
      expect(g.start, 'purpose');
      for (final p in g['purpose'].options) {
        var s = WizardSession.start(g).answer(p.value);
        var guard = 0;
        while (!s.isDone && guard++ < 30) {
          s = s.skip();
        }
        expect(s.isDone, isTrue, reason: p.value);
        expect(s.history, contains('size'));
      }
    });

    test('titles change with purpose', () {
      final g = assetGraph();
      expect(g['name'].titleFor({'purpose': 'shipping'}).ar, contains('المستلم'));
      expect(g['name'].titleFor({'purpose': 'food'}).ar, contains('المنتج'));
    });
  });

  group('WizardSession', () {
    test('branches by purpose: food asks for a date, shipping for an address', () {
      final g = assetGraph();
      final food = WizardSession.start(g).answer('food').answer('ar').answer('حليب');
      expect(food.current, 'price');
      expect(food.answer({'amount': '5'}).answer({'type': 'none'}).current, 'date');
      final ship = WizardSession.start(g).answer('shipping').answer('ar').answer('أحمد');
      expect(ship.current, 'address');
    });

    test('back keeps the answer, a new branch drops stale answers', () {
      final g = assetGraph();
      var s = WizardSession.start(g).answer('shipping').answer('ar').answer('أحمد').answer('جدة');
      expect(s.effectiveAnswers['address'], 'جدة');
      s = s.back().back().back();
      expect(s.current, 'language');
      expect(s.answers['language'], 'ar');
      s = s.back().answer('food').answer('ar').answer('خبز');
      expect(s.effectiveAnswers.containsKey('address'), isFalse);
    });

    test('defaults: purpose first, then remembered, then catch-all', () {
      final g = assetGraph();
      final s = WizardSession.start(
        g,
        previous: {
          'size': {'w': 4000, 'h': 3000},
        },
      );
      final size = g['size'];
      expect(s.defaultFor(size), {'w': 4000, 'h': 3000});
      expect(s.answer('shipping').defaultFor(size), {'w': 10000, 'h': 15000});
      expect(WizardSession.start(g).defaultFor(size), {'w': 5000, 'h': 2500});
    });

    test('skip on a required question takes its default; progress grows', () {
      final g = assetGraph();
      var s = WizardSession.start(g);
      expect(s.progress, 0);
      s = s.skip();
      expect(s.answers['purpose'], 'product');
      expect(s.progress, greaterThan(0));
      expect(s.canGoBack, isTrue);
      while (!s.isDone) {
        s = s.skip();
      }
      expect(s.progress, 1);
      expect(() => s.answer('x'), throwsStateError);
    });

    test('a required question without default refuses to skip', () {
      final g = QuestionGraph.fromJson({
        'start': 'a',
        'questions': [
          {'id': 'a', 'type': 'text', 'title': 'A', 'skippable': false},
        ],
      });
      expect(() => WizardSession.start(g).skip(), throwsStateError);
      expect(WizardSession.start(g).back().current, 'a');
    });
  });

  group('WizardAnswers', () {
    test('typed from the raw map, Arabic digits and Hijri', () {
      final a = WizardAnswers.fromMap({
        'purpose': 'pharmacy',
        'name': ' باراسيتامول ',
        'price': {'amount': '١٢٫٥', 'currency': 'SAR'},
        'barcode': {'type': 'ean13', 'value': '6281000000000'},
        'date': {'kind': 'expiry', 'calendar': 'hijri', 'value': '2027-03-01'},
        'batch': 'L7',
        'language': 'ar',
        'size': {'w': 5800, 'h': 4000},
      });
      expect(a.purpose, LabelPurpose.pharmacy);
      expect(a.name, 'باراسيتامول');
      expect(a.price, 12.5);
      expect(a.priceText, '12.50 ر.س');
      expect(a.hasCode, isTrue);
      expect(a.dateText, allOf(startsWith('انتهاء: '), endsWith('هـ')));
      expect(a.batchText, 'تشغيلة: L7');
      expect((a.widthHmm, a.heightHmm), (5800, 4000));
      expect(a.priceLed, isFalse);
    });

    test('English and empty values', () {
      final a = WizardAnswers.fromMap({
        'language': 'en',
        'price': {'amount': '3', 'currency': 'USD'},
        'barcode': {'type': 'qr', 'value': ''},
        'date': {'kind': 'production', 'value': '2026-01-02'},
      });
      expect(a.priceText, '3.00 USD');
      expect(a.qr, isTrue);
      expect(a.hasCode, isFalse);
      expect(a.dateText, 'MFG 2026/01/02');
      expect(const WizardAnswers(price: 2, language: LabelLanguage.en).priceText, 'SAR 2.00');
      expect(a.batchText, isNull);
    });
  });

  group('barcode tools', () {
    test('missing check digit is valid with a full-number fix', () {
      final c = checkBarcode(BarcodeSymbology.ean13, '628100000000');
      expect(c.ok, isTrue);
      expect(c.fixed, hasLength(13));
    });

    test('wrong check digit offers the corrected number', () {
      final good = '628100000000${gtinCheckDigit('628100000000')}';
      final bad = '${good.substring(0, 12)}${(int.parse(good[12]) + 1) % 10}';
      final c = checkBarcode(BarcodeSymbology.ean13, bad);
      expect(c.reason, 'check_digit');
      expect(c.fixed, good);
      expect(barcodeReasonAr(BarcodeSymbology.ean13, 'check_digit'), contains('رقم التحقق'));
      expect(barcodeReasonAr(BarcodeSymbology.ean13, 'length'), contains('12'));
    });

    test('charset errors have no fix; code128 checks pass through', () {
      expect(checkBarcode(BarcodeSymbology.ean8, 'abc').fixed, isNull);
      expect(checkBarcode(BarcodeSymbology.code128, 'SLS1').ok, isTrue);
    });

    test('generated codes are valid and use the GS1 in-store prefix', () {
      final r = Random(1);
      for (final s in BarcodeSymbology.values) {
        final v = generateBarcode(s, random: r);
        expect(barcodeDataError(s, v), isNull, reason: '$s $v');
        if (s == BarcodeSymbology.ean13 ||
            s == BarcodeSymbology.ean8 ||
            s == BarcodeSymbology.upca) {
          expect(v[0], '2');
        }
      }
    });
  });

  group('layout variants', () {
    const shelf = WizardAnswers(
      purpose: LabelPurpose.shelf,
      name: 'أرز بسمتي فاخر',
      price: 24.5,
      symbology: BarcodeSymbology.ean13,
      code: '6281000000003',
    );

    test('2–3 variants, sorted by score, static text', () {
      final v = LayoutVariantEngine.generate(shelf, id: 'w1');
      expect(v.length, inInclusiveRange(2, 3));
      for (var i = 1; i < v.length; i++) {
        expect(v[i - 1].score.total, greaterThanOrEqualTo(v[i].score.total));
      }
      final texts = v.first.document.elements.whereType<TextElement>().map((t) => t.text);
      expect(texts, containsAll(['أرز بسمتي فاخر', '24.50 ر.س']));
      expect(v.first.document.meta['generatedBy'], 'wizard');
      expect(v.map((x) => x.key).toSet().length, v.length);
    });

    test('hero variant leads with the price', () {
      final hero = LayoutVariantEngine.generate(
        shelf,
        id: 'w',
        max: 3,
      ).firstWhere((x) => x.key == 'hero');
      expect(hero.score.hierarchy, greaterThan(0.5));
    });

    test('QR and tiny labels are scored down', () {
      const tiny = WizardAnswers(
        name: 'اسم طويل جداً لمنتج لا يتسع في ملصق صغير',
        qr: true,
        code: 'https://example.com/p/1',
        widthHmm: 2000,
        heightHmm: 1000,
      );
      final v = LayoutVariantEngine.generate(tiny, id: 't');
      expect(v.first.score.total, lessThan(90));
      expect(v.expand((x) => x.score.issues), isNotEmpty);
    });

    test('scoring weights and the minimum font', () {
      const s = VariantScore(hierarchy: 1, fit: 1, legibility: 0);
      expect(s.total, 65);
      expect(minFontPt(203), greaterThanOrEqualTo(5));
      expect(minFontPt(600), 5);
    });
  });
  test('prefill answers later questions without moving', () {
    final s = WizardSession.start(assetGraph()).prefill({
      'name': 'أرز',
      'price': {'amount': '24.50', 'currency': 'SAR'},
      'nope': 1,
    });
    expect(s.question!.id, 'purpose');
    expect(s.history, isEmpty);
    expect(s.answers.keys, containsAll(['name', 'price']));
    expect(s.answers.containsKey('nope'), isFalse);
  });
}
