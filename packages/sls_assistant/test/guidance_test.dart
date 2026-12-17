import 'dart:convert';
import 'dart:io';

import 'package:sls_assistant/sls_assistant.dart';
import 'package:sls_core/sls_core.dart';
import 'package:test/test.dart';

Map<String, Object?> asset(String f) =>
    (jsonDecode(File('../../app/assets/smart/$f').readAsStringSync()) as Map)
        .cast<String, Object?>();

final engine = GuidanceEngine.fromJson(asset('guidance_rules.json'));
const fresh = GuidanceMemory();

List<String> ids(Map<String, Object?> f, {GuidanceMemory m = fresh, String? screen}) => [
  for (final t in engine.evaluate(f, m, screen: screen)) t.id,
];

LabelDocument doc(List<LabelElement> els, {int w = 5000, int h = 2500}) => LabelDocument(
  id: 'd',
  name: 'd',
  canvas: LabelCanvas(width: w, height: h),
  elements: els,
);

ElementCommon c(String id, {int w = 3000, int h = 1000}) => ElementCommon(
  id: id,
  frame: Frame(x: 100, y: 100, width: w, height: h),
);

void main() {
  group('FactCondition', () {
    test('ops', () {
      final f = {'n': 2, 's': 'zpl', 'b': true, 'z': 0, 'l': <int>[]};
      expect(const FactCondition('n', 'gt', 1).test(f), isTrue);
      expect(const FactCondition('n', 'lte', 1).test(f), isFalse);
      expect(const FactCondition('n', 'gte', 2).test(f), isTrue);
      expect(const FactCondition('n', 'lt', 3).test(f), isTrue);
      expect(const FactCondition('s', 'in', ['epl2', 'zpl']).test(f), isTrue);
      expect(const FactCondition('s', 'ne', 'tspl').test(f), isTrue);
      expect(const FactCondition('b', 'truthy').test(f), isTrue);
      expect(const FactCondition('z', 'falsy').test(f), isTrue);
      expect(const FactCondition('l', 'falsy').test(f), isTrue);
      expect(const FactCondition('missing', 'falsy').test(f), isTrue);
      expect(const FactCondition('missing', 'eq', 0).test(f), isFalse);
    });

    test('unknown op in JSON is rejected', () {
      expect(
        () => GuidanceRule.fromJson({
          'id': 'x',
          'title': 'x',
          'body': 'x',
          'when': [
            {'fact': 'a', 'op': 'like'},
          ],
        }),
        throwsFormatException,
      );
    });
  });

  group('GuidanceEngine', () {
    test('asset rules load; duplicate ids rejected', () {
      expect(engine.rules.length, greaterThanOrEqualTo(10));
      expect(engine.coach, isNotEmpty);
      expect(engine.tour, hasLength(3));
      final r = engine.rules.first;
      expect(() => GuidanceEngine([r, r]), throwsFormatException);
    });

    test('fresh install: add printer first, then create', () {
      final f = {Facts.printers: 0, Facts.designs: 0, Facts.printed: 0};
      expect(ids(f, screen: 'home'), ['no_printer', 'no_designs']);
      expect(engine.next(f, fresh)!.rule.action!.arg, '/printers/add');
    });

    test('printer not verified, then first print', () {
      final f = {
        Facts.printers: 1,
        Facts.printerVerified: false,
        Facts.designs: 2,
        Facts.printed: 0,
      };
      expect(ids(f, screen: 'home'), ['printer_unverified', 'first_print']);
      final v = {...f, Facts.printerVerified: true};
      expect(ids(v, screen: 'home'), ['first_print']);
      expect(ids(v, screen: 'home', m: fresh.withExpert(true)), isEmpty);
    });

    test('dismissals hide a tip; warnings ignore expert mode', () {
      final f = {
        Facts.barcodeInvalid: true,
        Facts.barcodeFix: '6281000000003',
        Facts.barcodeReason: 'خطأ.',
      };
      final m = fresh.withExpert(true);
      final tips = engine.evaluate(f, m, screen: 'editor');
      expect(tips.single.id, 'barcode_invalid_fix');
      expect(tips.single.body.ar, contains('6281000000003'));
      expect(ids(f, screen: 'editor', m: m.dismiss('barcode_invalid_fix')), isEmpty);
    });

    test('mastery fades a teaching tip', () {
      final f = {Facts.dataImported: true};
      expect(ids(f, screen: 'home'), ['data_imported']);
      final m = fresh.recordMastery('batch').recordMastery('batch');
      expect(ids(f, screen: 'home', m: m), isEmpty);
      expect(ids({Facts.manualRepeats: 3}, screen: 'editor'), ['save_template']);
      expect(ids({Facts.manualRepeats: 3}, m: fresh.recordMastery('template')), isEmpty);
    });

    test('v0.4.0 usability tips fade with mastery', () {
      expect(ids({Facts.lastPrinted: true}, screen: 'home'), ['print_last']);
      final printed = fresh.recordMastery('print').recordMastery('print').recordMastery('print');
      expect(ids({Facts.lastPrinted: true}, screen: 'home', m: printed), isEmpty);
      final lib = {Facts.printed: 3, Facts.products: 0};
      expect(ids(lib, screen: 'home'), ['library_suggest']);
      expect(ids({...lib, Facts.products: 2}, screen: 'home'), isEmpty);
      expect(ids(lib, screen: 'home', m: fresh.recordMastery('library')), isEmpty);
      final kb = {Facts.keyboard: true, Facts.designs: 1};
      expect(ids(kb, screen: 'home'), ['palette_tip']);
      expect(ids(kb, screen: 'home', m: fresh.recordMastery('palette')), isEmpty);
      expect(ids(kb, screen: 'home', m: fresh.withExpert(true)), isEmpty);
    });

    test('screens filter; null screen returns all', () {
      final f = {Facts.oversize: true, Facts.stockSize: '40×30', Facts.requiredEmpty: 2};
      expect(ids(f, screen: 'editor'), ['label_oversize', 'required_empty']);
      expect(ids(f, screen: 'home'), isEmpty);
      expect(ids(f), hasLength(2));
      final t = engine.evaluate(f, fresh).first;
      expect(t.body.ar, contains('40×30'));
    });

    test('coach marks per screen, none in expert mode, dismissable', () {
      expect(engine.coachFor('editor', fresh).map((c) => c.target), [
        'add-text',
        'review',
        'print',
      ]);
      expect(engine.coachFor('editor', fresh.withExpert(true)), isEmpty);
      expect(engine.coachFor('editor', fresh.dismiss('coach:editor_add')), hasLength(2));
      expect(engine.coachFor('printers', fresh).first.doAction, 'tap');
    });
  });

  group('GuidanceMemory', () {
    test('JSON round trip and reset keeps the mode', () {
      final m = fresh.dismiss('a').recordMastery('print', 2).markTourSeen().withExpert(true);
      final back = GuidanceMemory.fromJson(
        jsonDecode(jsonEncode(m.toJson())) as Map<String, Object?>,
      );
      expect(back.dismissed, {'a'});
      expect(back.masteryOf('print'), 2);
      expect(back.tourSeen, isTrue);
      expect(back.expert, isTrue);
      final r = back.resetTips();
      expect(r.dismissed, isEmpty);
      expect(r.mastery, isEmpty);
      expect(r.tourSeen, isFalse);
      expect(r.expert, isTrue);
    });
  });

  group('document facts', () {
    test('Arabic on ZPL/EPL2 fires the bitmap fact, not on TSPL', () {
      final d = doc([TextElement(c('t'), text: 'حليب طازج')]);
      expect(documentFacts(d, printerLanguage: 'ZPL')[Facts.arabicBitmap], isTrue);
      expect(documentFacts(d, printerLanguage: 'epl2')[Facts.arabicBitmap], isTrue);
      expect(documentFacts(d, printerLanguage: 'tspl')[Facts.arabicBitmap], isFalse);
      final en = doc([TextElement(c('t'), text: 'Milk')]);
      expect(documentFacts(en, printerLanguage: 'zpl')[Facts.arabicBitmap], isFalse);
    });

    test('invalid barcode carries a fix and an Arabic reason', () {
      final d = doc([
        BarcodeElement(c('b'), symbology: BarcodeSymbology.ean13, data: '6281000000000'),
      ]);
      final f = documentFacts(d);
      expect(f[Facts.barcodeInvalid], isTrue);
      expect(f[Facts.barcodeFix], '628100000000${gtinCheckDigit('628100000000')}');
      expect(f[Facts.barcodeReason], contains('رقم التحقق'));
    });

    test('oversize and required fields', () {
      final d = doc([TextElement(c('t'), text: 'x')], w: 5800, h: 4000);
      final f = documentFacts(
        d,
        stockW: 5000,
        stockH: 2500,
        requiredFields: {'name', 'price'},
        record: {'name': 'a', 'price': ' '},
      );
      expect(f[Facts.oversize], isTrue);
      expect(f[Facts.stockSize], '50×25');
      expect(f[Facts.requiredEmpty], 1);
      expect(documentFacts(d, stockW: 6000, stockH: 4000)[Facts.oversize], isFalse);
    });

    test('shrinkToStock scales canvas, frames and fonts', () {
      final d = doc([TextElement(c('t', w: 5000, h: 2000), text: 'x')], w: 10000, h: 5000);
      final s = shrinkToStock(d, 5000, 2500);
      expect((s.canvas.width, s.canvas.height), (5000, 2500));
      expect(s.elements.single.frame.width, 2500);
      expect(s.elements.single.style.fontSizePt, d.elements.single.style.fontSizePt / 2);
      expect(identical(shrinkToStock(d, 20000, 20000), d), isTrue);
    });
  });

  test('manualRepeatCount ignores template and wizard designs', () {
    LabelDocument d(Map<String, String> meta) =>
        doc([TextElement(c('t'), text: 'x')]).copyWith(meta: meta);
    expect(
      manualRepeatCount([
        d({}),
        d({}),
        d({}),
        d({'generatedBy': 'wizard'}),
      ]),
      3,
    );
    expect(
      manualRepeatCount([
        d({'templateId': 'a'}),
        d({'userTemplateId': 'b'}),
      ]),
      0,
    );
    expect(manualRepeatCount(const []), 0);
  });

  group('FirstLabelChecklist', () {
    test('progress follows the facts', () {
      final none = FirstLabelChecklist.fromFacts(const {});
      expect(none.doneCount, 0);
      expect(none.current!.id, 'printer');
      final two = FirstLabelChecklist.fromFacts({Facts.printers: 1, Facts.designs: 3});
      expect(two.current!.id, 'print');
      expect(two.progress, closeTo(2 / 3, 1e-9));
      final all = FirstLabelChecklist.fromFacts({
        Facts.printers: 1,
        Facts.designs: 1,
        Facts.printed: 5,
      });
      expect(all.complete, isTrue);
      expect(all.current, isNull);
    });
  });

  group('HelpCenter', () {
    final help = HelpCenter.fromJson(asset('help_ar_en.json'));

    test('normalized Arabic search: taa marbuta, hamza, al-', () {
      expect(help.search('طابعه').first.id, 'add_printer');
      expect(help.search('إضافة الطابعة').first.id, 'add_printer');
      expect(help.search('رقم التحقق').first.id, 'barcode_check');
      expect(help.search('الباركود').first.id, 'barcode_check');
    });

    test('English, multi-word AND, empty query, misses', () {
      expect(help.search('batch excel').first.id, 'batch_print');
      expect(help.search('').length, help.articles.length);
      expect(help.search('zzzz'), isEmpty);
      expect(help.search('عربي zpl').first.id, 'arabic_printing');
    });

    test('per-screen article and by id', () {
      expect(help.forScreen('printers')!.id, 'add_printer');
      expect(help.byId('modes')!.title.ar, contains('الخبير'));
      expect(help.forScreen('nope'), isNull);
    });
  });
}
