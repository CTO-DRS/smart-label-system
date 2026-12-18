import 'dart:convert';

import 'package:sls_core/sls_core.dart';
import 'package:sls_printing/sls_printing.dart';
import 'package:test/test.dart';

import 'helpers.dart';

final now = DateTime(2026, 12, 16, 8);

LabelDocument template({bool serial = false, bool arabic = true}) => docOf([
  TextElement(c('name', 100, 100, 4000, 500), text: arabic ? '{{name}}' : '{{sku}}'),
  BarcodeElement(
    c('bc', 100, 800, 3500, 1200),
    symbology: BarcodeSymbology.ean13,
    data: '',
  ).withCommon(binding: () => const DataBinding(field: 'barcode')),
  if (serial) TextElement(c('sn', 100, 2100, 3000, 300), text: r'SN{{$seq|pad:5}}'),
]);

PrintPlanner planner({int? memory, int w = 5000, int h = 2500}) => PrintPlanner(
  printer: tlp(203),
  profile: media(w: w, h: h),
  memoryBytes: memory,
);

List<Map<String, Object?>> records(int n) => [
  for (var i = 0; i < n; i++)
    {'name': 'منتج $i', 'sku': 'S$i', 'barcode': '590123412345', 'qty': '${i % 3}'},
];

void main() {
  test('100 records x 2 copies: identical copies use printer P n', () {
    final p = BatchPlanner.plan(
      template: template(),
      records: records(100),
      planner: planner(),
      options: const BatchOptions(copies: 2),
      now: now,
    );
    expect(p.count(RecordStatus.ok), 100);
    expect(p.perCopyMerge, isFalse);
    expect(p.labels.length, 100);
    expect(p.totalLabels, 200);
    expect(p.records.first.path, PrintPath.hybrid, reason: 'Arabic text is bitmap, EAN native');
    expect(p.maxRasterBytes, greaterThan(0));
    expect(p.jobs(maxLabels: 50).length, 4);
    expect(p.jobs(maxLabels: 50).first.length, 25);
  });

  test('per-copy serials merge every copy with a running sequence', () {
    final p = BatchPlanner.plan(
      template: template(serial: true),
      records: records(3),
      planner: planner(),
      options: const BatchOptions(copies: 2),
      now: now,
    );
    expect(p.perCopyMerge, isTrue);
    expect(p.totalLabels, 6);
    final sns = [for (final l in p.labels) (l.document.elementById('sn')! as TextElement).text];
    expect(sns, ['SN00001', 'SN00002', 'SN00003', 'SN00004', 'SN00005', 'SN00006']);
    expect(p.labels.every((l) => l.printerCopies == 1), isTrue);
  });

  test('a later chunk of records continues the sequence (print queue)', () {
    BatchPlan part(int from, int to, int seq) => BatchPlanner.plan(
      template: template(serial: true),
      records: records(3),
      planner: planner(),
      options: BatchOptions(copies: 2, from: from, to: to, sequenceStart: seq, maxLabels: 4),
      now: now,
    );
    final a = part(1, 2, 0);
    final b = part(3, 3, a.totalLabels);
    final sns = [
      for (final l in [...a.labels, ...b.labels])
        (l.document.elementById('sn')! as TextElement).text,
    ];
    expect(sns, ['SN00001', 'SN00002', 'SN00003', 'SN00004', 'SN00005', 'SN00006']);
    expect(b.labels.first.sequence, 4);
  });

  test('copies from a column: 0 skips, invalid flags, range limits', () {
    final recs = records(6)..add({'name': 'x', 'barcode': '590123412345', 'qty': 'abc'});
    final p = BatchPlanner.plan(
      template: template(),
      records: recs,
      planner: planner(),
      options: const BatchOptions(copiesField: 'qty', from: 2),
      now: now,
    );
    expect(p.records.first.recordIndex, 1);
    expect(
      [for (final r in p.records) r.status],
      [
        RecordStatus.ok, // qty 1
        RecordStatus.ok, // qty 2
        RecordStatus.skipped, // qty 0
        RecordStatus.ok,
        RecordStatus.ok,
        RecordStatus.invalid,
      ],
    );
    expect(p.records.last.error, 'copies.invalid');
    expect(p.totalLabels, 1 + 2 + 1 + 2);
  });

  test('bad bar code data marks the record invalid with the merge issue', () {
    final recs = records(2);
    recs[1] = {...recs[1], 'barcode': '5901234123450'};
    final p = BatchPlanner.plan(template: template(), records: recs, planner: planner(), now: now);
    expect(p.records[1].status, RecordStatus.invalid);
    expect(p.records[1].issues.single.code, 'barcode.check_digit');
    expect(p.hasProblems, isTrue);
    expect(p.labels.length, 1);
  });

  test('memory check through the Phase 2 planner blocks every record', () {
    final p = BatchPlanner.plan(
      template: template(),
      records: records(2),
      planner: planner(memory: 1000),
      now: now,
    );
    expect(p.count(RecordStatus.blocked), 2);
    expect(p.records.first.error, 'memory.image_buffer');
    expect(p.labels, isEmpty);
  });

  test('ASCII-only record is all native (0 bitmap bytes)', () {
    final p = BatchPlanner.plan(
      template: template(arabic: false),
      records: records(1),
      planner: planner(),
      now: now,
    );
    expect(p.records.single.path, PrintPath.native);
    expect(p.records.single.rasterBytes, 0);
  });

  test('batch size limit', () {
    expect(
      () => BatchPlanner.plan(
        template: template(),
        records: records(10),
        planner: planner(),
        options: const BatchOptions(copies: 5, maxLabels: 20),
        now: now,
      ),
      throwsA(isA<BatchException>()),
    );
  });

  test('encodeEpl2 with per-plan copies writes P n per label', () async {
    final pl = planner();
    final p = BatchPlanner.plan(
      template: template(arabic: false),
      records: records(2),
      planner: pl,
      options: const BatchOptions(copies: 3),
      now: now,
    );
    final plans = [for (final l in p.labels) await pl.plan(l.document, BoxRasterizer())];
    final out = latin1.decode(
      encodeEpl2(plans, media(), copiesPerPlan: [for (final l in p.labels) l.printerCopies]),
    );
    expect(RegExp(r'^P3$', multiLine: true).allMatches(out).length, 2);
    expect(() => encodeEpl2(plans, media(), copiesPerPlan: [1]), throwsArgumentError);
  });
}
