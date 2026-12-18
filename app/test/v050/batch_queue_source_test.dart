import 'dart:convert';

import 'package:flutter_test/flutter_test.dart';
import 'package:sls_app/features/queue/application/batch_queue_source.dart';
import 'package:sls_core/sls_core.dart';

import '../printing/fakes.dart';

final template = LabelDocument(
  id: 'd1',
  name: 'serials',
  canvas: const LabelCanvas(width: 5000, height: 2500),
  elements: const [
    TextElement(
      ElementCommon(id: 'sn', frame: Frame(x: 200, y: 200, width: 3000, height: 500)),
      text: r'SN{{$seq|pad:5}} {{sku}}',
    ),
  ],
);

BatchQueueSource source({String? copiesField}) => BatchQueueSource(
  template: template,
  records: [
    for (var i = 0; i < 6; i++) {'sku': 'S$i', 'qty': '${i % 3}'},
  ],
  setup: tcpPrinter(),
  spec: BatchQueueSpec(designId: 'd1', start: 1, copiesField: copiesField),
  rasterizerFor: (_) async => BoxRasterizer(),
  now: DateTime.utc(2026, 12, 18),
);

void main() {
  test('chunks continue the serial; a fresh source replans earlier rows first', () async {
    final s = source();
    final a = await s.chunk(0, 2); // rows 2-3
    expect(a.labels, 2);
    final text = latin1.decode(a.bytes);
    expect(text, allOf(contains('SN00001 S1'), contains('SN00002 S2')));
    // After a restart: a new source asked for unit 3 (row 5) directly.
    final b = await source().chunk(3, 1);
    expect(latin1.decode(b.bytes), contains('SN00004 S4'));
    expect((b.payload! as QueueDelivery).pages, isNull, reason: 'raw bytes for EPL2');
  });

  test('rows with zero copies are skipped and do not advance the serial', () async {
    final s = source(copiesField: 'qty');
    final c = await s.chunk(0, 5); // rows 2..6: qty 1,2,0,1,2
    expect(c.labels, 6);
    expect(c.skippedUnits, 1);
    final b = await source(copiesField: 'qty').chunk(4, 1); // row 6 after 4 labels
    expect(latin1.decode(b.bytes), contains('SN00005 S5'));
  });
}
