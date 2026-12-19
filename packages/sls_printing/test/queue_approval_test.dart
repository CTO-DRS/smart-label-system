import 'package:sls_printing/sls_printing.dart';
import 'package:test/test.dart';

import 'queue_test.dart' show make;

void main() {
  test('a job awaiting approval never prints until approved', () async {
    final f = make();
    await f.q.init();
    final j = await f.q.enqueue(
      printerId: 'p1',
      title: 'أسعار',
      totalUnits: 30,
      needsApproval: true,
      requestedBy: 'مشغّل ١',
    );
    await f.q.idle();
    expect(f.q.job(j.id)!.state, QueueJobState.awaitingApproval);
    expect(f.q.awaitingCount, 1);
    expect(f.q.openCount, 1);
    expect(f.tr.units, isEmpty);
    // Resume/retry do not bypass approval.
    await f.q.resume(j.id);
    expect(await f.q.retry(j.id), isFalse);
    await f.q.idle();
    expect(f.tr.units, isEmpty);
    // Survives a restart still held.
    final again = make(store: f.store);
    await again.q.init();
    await again.q.idle();
    expect(again.q.job(j.id)!.state, QueueJobState.awaitingApproval);
    expect(again.q.job(j.id)!.requestedBy, 'مشغّل ١');
    expect(await again.q.approve(j.id, 'مشرف'), isTrue);
    await again.q.idle();
    final done = again.q.job(j.id)!;
    expect(done.state, QueueJobState.done);
    expect(done.approvedBy, 'مشرف');
    expect(again.tr.units.length, 30);
    expect(await again.q.approve(j.id, 'مشرف'), isFalse, reason: 'only held jobs');
  });

  test('reject cancels with nothing printed; cancel also works while held', () async {
    final f = make();
    await f.q.init();
    final a = await f.q.enqueue(printerId: 'p1', title: 'a', totalUnits: 5, needsApproval: true);
    final b = await f.q.enqueue(printerId: 'p1', title: 'b', totalUnits: 5, needsApproval: true);
    final c = await f.q.enqueue(printerId: 'p1', title: 'c', totalUnits: 5);
    await f.q.idle();
    expect(f.q.job(c.id)!.state, QueueJobState.done, reason: 'held jobs do not block the printer');
    expect(await f.q.reject(a.id, 'مدير'), isTrue);
    await f.q.cancel(b.id);
    final ra = f.q.job(a.id)!;
    expect((ra.state, ra.error, ra.approvedBy), (QueueJobState.cancelled, 'rejected', 'مدير'));
    expect(f.q.job(b.id)!.state, QueueJobState.cancelled);
    expect(f.tr.units.length, 5);
    expect(f.q.awaitingCount, 0);
  });
}
