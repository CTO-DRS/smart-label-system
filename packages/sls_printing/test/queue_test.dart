import 'dart:async';
import 'dart:io';
import 'dart:typed_data';

import 'package:sls_printing/sls_printing.dart';
import 'package:test/test.dart';

/// [labelBytes] bytes per unit, one label per unit; units listed in
/// [skip] make no label. Counts how many chunk buffers are alive at once.
class FakeSource implements QueueChunkSource {
  FakeSource({this.labelBytes = 16, this.skip = const {}});
  final int labelBytes;
  final Set<int> skip;
  final asked = <(int, int)>[];
  int alive = 0, maxAlive = 0;

  @override
  Future<QueueChunk> chunk(int from, int count) async {
    asked.add((from, count));
    final units = [
      for (var u = from; u < from + count; u++)
        if (!skip.contains(u)) u,
    ];
    final b = Uint8List(units.length * labelBytes);
    for (var i = 0; i < units.length; i++) {
      b[i * labelBytes] = units[i] & 0xff; // first byte tags the unit
    }
    alive++;
    if (alive > maxAlive) maxAlive = alive;
    return QueueChunk(bytes: b, labels: units.length, skippedUnits: count - units.length);
  }
}

/// Counts bytes like a printer; can fail on the n-th write.
class FakeTransport implements PrinterTransport {
  FakeTransport(this.source);
  final FakeSource source;
  int bytes = 0, writes = 0;
  int? failOnWrite;
  int? failSent; // bytesSent reported with the failure
  bool failOpen = false;
  final units = <int>[];
  Completer<void>? gate;

  @override
  String get describe => 'fake';
  @override
  Future<void> open() async {
    if (failOpen) throw TransportException('offline');
  }

  @override
  Future<int> write(Uint8List b) async {
    writes++;
    if (gate != null) await gate!.future;
    source.alive--;
    if (failOnWrite == writes) throw TransportException('broken pipe', bytesSent: failSent);
    bytes += b.length;
    for (var i = 0; i < b.length; i += source.labelBytes) {
      units.add(b[i]);
    }
    return b.length;
  }

  @override
  Future<void> close() async {}
}

({QueueEngine q, FakeSource src, FakeTransport tr, MemoryQueueStore store}) make({
  MemoryQueueStore? store,
  FakeSource? src,
}) {
  final s = src ?? FakeSource();
  final tr = FakeTransport(s);
  final st = store ?? MemoryQueueStore();
  final q = QueueEngine(
    store: st,
    sourceFor: (_) async => s,
    sender: TransportQueueSender((_) => tr),
  );
  return (q: q, src: s, tr: tr, store: st);
}

void main() {
  test('runs a job in chunks and persists progress', () async {
    final f = make();
    await f.q.init();
    final j = await f.q.enqueue(printerId: 'p1', title: 'أسعار', totalUnits: 120, chunkUnits: 50);
    await f.q.idle();
    final done = f.q.job(j.id)!;
    expect(done.state, QueueJobState.done);
    expect((done.sentUnits, done.sentLabels), (120, 120));
    expect(f.src.asked, [(0, 50), (50, 50), (100, 20)]);
    expect(f.tr.units.length, 120);
    final again = make(store: f.store);
    await again.q.init();
    expect(again.q.job(j.id)!.state, QueueJobState.done);
  });

  test('a write that sent 0 bytes: retry continues from the failed chunk', () async {
    final f = make();
    await f.q.init();
    f.tr.failOnWrite = 2;
    f.tr.failSent = 0; // the transport knows nothing went out
    final j = await f.q.enqueue(printerId: 'p1', title: 't', totalUnits: 100, chunkUnits: 25);
    await f.q.idle();
    var s = f.q.job(j.id)!;
    expect(s.state, QueueJobState.failed);
    expect((s.sentUnits, s.uncertain), (25, null));
    f.tr.failOnWrite = null;
    expect(await f.q.retry(j.id), isTrue);
    await f.q.idle();
    s = f.q.job(j.id)!;
    expect(s.state, QueueJobState.done);
    expect(f.tr.units, [for (var u = 0; u < 100; u++) u], reason: 'each label exactly once');
  });

  test('a write that broke midway is never resent without an answer', () async {
    final f = make();
    await f.q.init();
    f.tr.failOnWrite = 2; // bytesSent unknown
    final j = await f.q.enqueue(printerId: 'p1', title: 't', totalUnits: 100, chunkUnits: 25);
    await f.q.idle();
    var s = f.q.job(j.id)!;
    expect(s.uncertain, const UncertainRange(25, 25, labels: 25));
    expect(await f.q.retry(j.id), isFalse);
    expect(f.q.job(j.id)!.state, QueueJobState.failed);
    f.tr.failOnWrite = null;
    await f.q.resolveUncertain(j.id, UncertainAnswer.someFrom, fromUnit: 40);
    await f.q.idle();
    s = f.q.job(j.id)!;
    expect(s.state, QueueJobState.done);
    expect(f.tr.units, [for (var u = 0; u < 25; u++) u, for (var u = 40; u < 100; u++) u]);
    expect(
      () => f.q.resolveUncertain(j.id, UncertainAnswer.someFrom, fromUnit: 3),
      returnsNormally,
      reason: 'no doubt left: ignored',
    );
  });

  test('all printed / none printed answers', () async {
    final f = make();
    await f.q.init();
    f.tr.failOnWrite = 1;
    final j = await f.q.enqueue(printerId: 'p1', title: 't', totalUnits: 10, chunkUnits: 10);
    await f.q.idle();
    await f.q.resolveUncertain(j.id, UncertainAnswer.allPrinted);
    expect(f.q.job(j.id)!.state, QueueJobState.done);
    expect(f.q.job(j.id)!.sentLabels, 10);
    f.tr.failOnWrite = 2;
    final k = await f.q.enqueue(printerId: 'p1', title: 't', totalUnits: 10, chunkUnits: 10);
    await f.q.idle();
    f.tr.failOnWrite = null;
    await f.q.resolveUncertain(k.id, UncertainAnswer.nonePrinted);
    await f.q.idle();
    expect(f.q.job(k.id)!.state, QueueJobState.done);
    expect(f.tr.units.length, 10);
  });

  test('pause after the current chunk, resume, cancel', () async {
    final f = make();
    await f.q.init();
    f.tr.gate = Completer();
    final j = await f.q.enqueue(printerId: 'p1', title: 't', totalUnits: 100, chunkUnits: 10);
    await pumpEventQueue();
    expect(f.q.job(j.id)!.state, QueueJobState.printing);
    await f.q.pause(j.id);
    expect(f.q.requested(j.id), QueueJobState.paused);
    f.tr.gate!.complete();
    f.tr.gate = null;
    await f.q.idle();
    expect(f.q.job(j.id)!.state, QueueJobState.paused);
    expect(f.q.job(j.id)!.sentUnits, 10, reason: 'the chunk in flight finished');
    await f.q.resume(j.id);
    await f.q.idle();
    expect(f.q.job(j.id)!.state, QueueJobState.done);
    final k = await f.q.enqueue(printerId: 'p2', title: 't', totalUnits: 5);
    await f.q.pause(k.id);
    await f.q.cancel(k.id);
    await f.q.idle();
    expect(f.q.job(k.id)!.state, QueueJobState.cancelled);
    await f.q.clearFinished();
    expect(f.q.jobs, isEmpty);
  });

  test('a restart mid-chunk leaves that chunk in doubt; between chunks pauses', () async {
    final now = DateTime.utc(2026, 12, 18);
    final store = MemoryQueueStore([
      QueueJob(
        id: 'a',
        printerId: 'p1',
        title: 't',
        totalUnits: 100,
        createdAt: now,
        state: QueueJobState.printing,
        sentUnits: 50,
        uncertain: const UncertainRange(50, 25),
      ),
      QueueJob(
        id: 'b',
        printerId: 'p2',
        title: 't',
        totalUnits: 10,
        createdAt: now,
        state: QueueJobState.printing,
      ),
    ]);
    final f = make(store: store);
    await f.q.init();
    await f.q.idle();
    expect(f.q.job('a')!.state, QueueJobState.failed);
    expect(f.q.job('a')!.uncertain, const UncertainRange(50, 25));
    expect(f.q.job('b')!.state, QueueJobState.paused);
    expect(f.tr.writes, 0, reason: 'nothing resent after a restart');
  });

  test('per-printer queues: jobs on one printer run in order', () async {
    final f = make();
    await f.q.init();
    final a = await f.q.enqueue(printerId: 'p1', title: 'a', totalUnits: 3, chunkUnits: 1);
    final b = await f.q.enqueue(printerId: 'p1', title: 'b', totalUnits: 2, chunkUnits: 1);
    await f.q.idle();
    expect(f.tr.units, [0, 1, 2, 0, 1]);
    expect(f.q.job(a.id)!.state, QueueJobState.done);
    expect(f.q.job(b.id)!.state, QueueJobState.done);
    expect(f.q.openCount, 0);
  });

  test('skipped units are counted; ETA appears after a chunk', () async {
    final f = make(src: FakeSource(skip: {3, 4}));
    await f.q.init();
    f.tr.gate = Completer();
    final j = await f.q.enqueue(printerId: 'p1', title: 't', totalUnits: 20, chunkUnits: 10);
    await pumpEventQueue();
    expect(f.q.eta(j.id), isNull);
    f.tr.gate!.complete();
    f.tr.gate = null;
    await f.q.idle();
    expect(f.q.job(j.id)!.skippedUnits, 2);
    expect(f.q.job(j.id)!.sentLabels, 18);
    expect(f.q.eta(j.id), Duration.zero);
  });

  test('JSON file store round trip, atomic replace', () async {
    final dir = await Directory.systemTemp.createTemp('q');
    addTearDown(() => dir.delete(recursive: true));
    final store = JsonFileQueueStore(File('${dir.path}/queue.json'));
    expect(await store.load(), isEmpty);
    final j = QueueJob(
      id: 'x',
      printerId: 'p',
      title: 'تمر',
      totalUnits: 7,
      createdAt: DateTime.utc(2026),
      spec: const {'designId': 'd1', 'from': 2},
      uncertain: const UncertainRange(1, 2, labels: 4),
    );
    await store.saveAll([j]);
    final back = (await store.load()).single;
    expect(back.toJson(), j.toJson());
    expect(File('${dir.path}/queue.json.tmp').existsSync(), isFalse);
  });

  test('10 000 rows stream through one chunk at a time', () async {
    // 20 KB per label: holding every label would need ~200 MB.
    final f = make(src: FakeSource(labelBytes: 20 * 1024));
    await f.q.init();
    final rss0 = ProcessInfo.currentRss;
    var peak = rss0;
    final sub = f.q.changes.listen((_) {
      final r = ProcessInfo.currentRss;
      if (r > peak) peak = r;
    });
    final j = await f.q.enqueue(printerId: 'p1', title: 'كبير', totalUnits: 10000, chunkUnits: 100);
    await f.q.idle();
    await sub.cancel();
    final s = f.q.job(j.id)!;
    expect(s.state, QueueJobState.done);
    expect(s.sentLabels, 10000);
    expect(f.tr.bytes, 10000 * 20 * 1024);
    expect(f.src.maxAlive, 1, reason: 'never more than one chunk encoded at once');
    expect(peak - rss0, lessThan(120 * 1024 * 1024), reason: 'far below 200 MB of labels');
  });
}
