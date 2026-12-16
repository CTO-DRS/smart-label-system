import 'package:sls_assistant/sls_assistant.dart';
import 'package:sls_core/sls_core.dart';
import 'package:test/test.dart';

void main() {
  test('Phase 0 gate request: 100 labels from Excel, Arabic', () {
    final i = IntentParser.parse(
      'اطبع ١٠٠ ملصق من ملف الإكسل بمقاس 50×25 فيه الاسم والسعر والباركود',
    );
    expect(i.actions, containsAll([IntentAction.print, IntentAction.import]));
    expect(i.count, 100);
    expect((i.widthMm, i.heightMm), (50.0, 25.0));
    expect(i.source, DataSourceKind.xlsx);
    expect(i.contents, {ContentKind.name, ContentKind.price, ContentKind.barcode});
    expect(i.symbology, BarcodeSymbology.ean13);
    expect(i.unknownWords, isEmpty);
  });

  test('design request with QR, Hijri expiry, copies in words, cm', () {
    final i = IntentParser.parse(
      'صمم ملصق سعر 4 في 3 سم مع كيو ار وتاريخ انتهاء هجري، نسختين لكل منتج',
    );
    expect(i.actions, contains(IntentAction.create));
    expect((i.widthMm, i.heightMm), (40.0, 30.0));
    expect(i.contents, containsAll([ContentKind.price, ContentKind.qr, ContentKind.expiry]));
    expect(i.hijri, isTrue);
    expect(i.copies, 2);
  });

  test('English, code 128, number words, by quantity', () {
    final i = IntentParser.parse(
      'print twenty labels 58x40 mm with name and code128 barcode by quantity',
    );
    expect(i.count, 20);
    expect(i.symbology, BarcodeSymbology.code128);
    expect(i.copiesFromQuantity, isTrue);
    expect((i.widthMm, i.heightMm), (58.0, 40.0));
  });

  test('unknown words are reported, low confidence', () {
    final (i, n) = IntentParser.parseWithStats('بلا بلا شيء غريب');
    expect(i.isEmpty, isTrue);
    expect(i.confidence(n), lessThan(0.5));
    final plan = AssistantPlanner.plan('بلا بلا شيء غريب');
    expect(plan.understood, isFalse);
    expect(plan.questions, isNotEmpty);
  });

  test('plan: create → import → map → preview → print (confirm)', () {
    final p = AssistantPlanner.plan(
      'اطبع 100 ملصق من ملف الاكسل بمقاس 50×25 فيه الاسم والسعر والباركود',
    );
    expect(
      [for (final s in p.steps) s.kind],
      [
        PlanStepKind.createDesign,
        PlanStepKind.importData,
        PlanStepKind.mapColumns,
        PlanStepKind.previewBatch,
        PlanStepKind.print,
      ],
    );
    expect(p.steps.first.ar, contains('50×25'));
    expect(p.steps[3].ar, contains('100 سجل'));
    expect(p.understood, isTrue);
  });

  test('generator: bound, valid, inside the label, no errors from advisor', () {
    final i = IntentParser.parse('صمم ملصق 50×25 فيه الاسم والسعر والباركود وتاريخ الانتهاء');
    final d = DesignGenerator.generate(i, id: 'g', now: DateTime(2026, 12, 16));
    expect(validateDocument(d).where((x) => x.severity == Severity.error), isEmpty);
    final fields = {for (final e in d.elements) ?e.binding?.field};
    expect(fields, containsAll(['name_ar', 'price', 'barcode', 'expiry']));
    final errors = DesignAdvisor.review(
      d,
      now: DateTime(2026, 12, 16),
    ).where((s) => s.level == AdviceLevel.error);
    expect(errors, isEmpty);
    for (final e in d.elements) {
      expect(e.frame.x + e.frame.width, lessThanOrEqualTo(d.canvas.width));
      expect(e.frame.y + e.frame.height, lessThanOrEqualTo(d.canvas.height));
    }
  });

  test('generator with QR keeps a square code in its own column', () {
    final d = DesignGenerator.generate(IntentParser.parse('ملصق 60×40 مع الاسم و qr'), id: 'q');
    final q = d.elements.whereType<QrElement>().single;
    expect(q.frame.width, q.frame.height);
  });

  test('providers: local by default; cloud only with consent and a provider', () async {
    final reg = ProviderRegistry(cloud: const DisabledCloudProvider());
    expect(reg.select(const AssistantSettings()).isLocal, isTrue);
    expect(reg.select(const AssistantSettings(cloudEnabled: true)).isLocal, isTrue);
    final cloud = reg.select(const AssistantSettings(cloudEnabled: true, cloudConsent: true));
    expect(cloud.id, 'cloud.disabled');
    await expectLater(cloud.interpret('x'), throwsA(isA<AssistantUnavailable>()));
    final local = await const RuleBasedProvider().interpret('اطبع 5 ملصقات');
    expect(local.intent.count, 5);
  });
}
