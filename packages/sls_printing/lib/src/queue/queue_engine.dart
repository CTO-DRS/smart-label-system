import 'dart:async';
import 'dart:math';

import 'queue_io.dart';
import 'queue_job.dart';
import 'queue_rate.dart';
import 'queue_store.dart';

/// Builds the chunk source for a job (from its [QueueJob.spec]).
typedef QueueSourceFor = Future<QueueChunkSource> Function(QueueJob job);

/// Persistent per-printer print queue (pure Dart).
///
/// Jobs for one printer run one after another; different printers run side
/// by side. A job is sent chunk by chunk ([QueueChunkSource]); progress is
/// saved after each chunk, so pause, a failure or an app restart continue
/// from the first unit not sent. A chunk whose fate is unknown (broken write,
/// or the app stopped mid-send) is never resent silently: the job waits in
/// [QueueJobState.failed] with [QueueJob.uncertain] until
/// [resolveUncertain] gets the user's answer.
class QueueEngine {
  QueueEngine({
    required this.store,
    required this.sourceFor,
    required this.sender,
    DateTime Function()? clock,
  }) : _now = clock ?? DateTime.now;

  final QueueStore store;
  final QueueSourceFor sourceFor;
  final QueueSender sender;
  final DateTime Function() _now;

  final List<QueueJob> _jobs = [];
  final Map<String, Future<void>> _drains = {};
  final Map<String, QueueJobState> _requests = {};
  final Map<String, QueueRate> _rates = {};
  final _changes = StreamController<void>.broadcast();
  var _seq = 0;

  List<QueueJob> get jobs => List.unmodifiable(_jobs);
  Stream<void> get changes => _changes.stream;
  QueueJob? job(String id) => _jobs.where((j) => j.id == id).firstOrNull;

  /// A pause or cancel waiting for the current chunk to finish.
  QueueJobState? requested(String id) => _requests[id];

  /// Jobs not finished (shell badge).
  int get openCount => _jobs.where((j) => !j.state.finished).length;

  /// Loads the saved queue. A job saved as printing stopped with the app:
  /// with a chunk in flight it becomes failed with that chunk in doubt,
  /// otherwise paused. Pending jobs start.
  Future<void> init() async {
    _jobs
      ..clear()
      ..addAll(await store.load());
    for (var i = 0; i < _jobs.length; i++) {
      final j = _jobs[i];
      if (j.state != QueueJobState.printing) continue;
      _jobs[i] = j.uncertain != null
          ? j.copyWith(state: QueueJobState.failed, error: () => 'app.stopped')
          : j.copyWith(state: QueueJobState.paused);
    }
    await _save();
    _kick();
  }

  Future<QueueJob> enqueue({
    required String printerId,
    required String title,
    required int totalUnits,
    Map<String, Object?> spec = const {},
    int chunkUnits = 50,
    bool needsApproval = false,
    String? requestedBy,
  }) async {
    if (totalUnits < 1) throw RangeError.value(totalUnits, 'totalUnits');
    if (chunkUnits < 1) throw RangeError.value(chunkUnits, 'chunkUnits');
    final t = _now();
    final j = QueueJob(
      id: '${t.microsecondsSinceEpoch.toRadixString(36)}-${(_seq++).toRadixString(36)}',
      printerId: printerId,
      title: title,
      totalUnits: totalUnits,
      chunkUnits: chunkUnits,
      spec: Map.unmodifiable(spec),
      createdAt: t,
      updatedAt: t,
      state: needsApproval ? QueueJobState.awaitingApproval : QueueJobState.pending,
      requestedBy: requestedBy,
    );
    _jobs.add(j);
    await _save();
    _kick();
    return j;
  }

  /// Releases a job held for approval; [by] is recorded on the job. The app
  /// checks the approver's PIN and role before calling this.
  Future<bool> approve(String id, String by) async {
    if (job(id)?.state != QueueJobState.awaitingApproval) return false;
    await _change(id, (j) => j.copyWith(state: QueueJobState.pending, approvedBy: by));
    return true;
  }

  /// Rejects a job held for approval: it ends cancelled, nothing printed.
  Future<bool> reject(String id, String by) async {
    if (job(id)?.state != QueueJobState.awaitingApproval) return false;
    await _change(
      id,
      (j) => j.copyWith(state: QueueJobState.cancelled, approvedBy: by, error: () => 'rejected'),
    );
    return true;
  }

  /// Jobs held for approval (badge, approver's list).
  int get awaitingCount => _jobs.where((j) => j.state == QueueJobState.awaitingApproval).length;

  /// Pending jobs pause at once; a printing job after its current chunk.
  Future<void> pause(String id) => _change(id, (j) {
    if (j.state == QueueJobState.printing) _requests[id] = QueueJobState.paused;
    return j.state == QueueJobState.pending ? j.copyWith(state: QueueJobState.paused) : null;
  });

  Future<void> resume(String id) => _change(
    id,
    (j) => j.state == QueueJobState.paused && j.uncertain == null
        ? j.copyWith(state: QueueJobState.pending)
        : null,
  );

  /// Cancels; a printing job stops after its current chunk.
  Future<void> cancel(String id) => _change(id, (j) {
    if (j.state.finished) return null;
    if (j.state == QueueJobState.printing) {
      _requests[id] = QueueJobState.cancelled;
      return null;
    }
    return j.copyWith(state: QueueJobState.cancelled);
  });

  /// Continues a failed job from its first unsent unit. Refused (returns
  /// false) while a chunk is in doubt.
  Future<bool> retry(String id) async {
    final j = job(id);
    if (j == null || j.state != QueueJobState.failed || j.uncertain != null) return false;
    await _change(id, (j) => j.copyWith(state: QueueJobState.pending, error: () => null));
    return true;
  }

  /// Settles a chunk in doubt with the user's answer, then continues.
  /// [fromUnit] (0-based within the job) is required for
  /// [UncertainAnswer.someFrom] and must lie inside the chunk.
  Future<void> resolveUncertain(String id, UncertainAnswer answer, {int? fromUnit}) =>
      _change(id, (j) {
        final u = j.uncertain;
        if (u == null) return null;
        final (int next, int labels) = switch (answer) {
          UncertainAnswer.nonePrinted => (u.from, 0),
          UncertainAnswer.allPrinted => (u.end, u.labels),
          UncertainAnswer.someFrom => (_inside(fromUnit, u), 0),
        };
        return j.copyWith(
          state: next >= j.totalUnits ? QueueJobState.done : QueueJobState.pending,
          sentUnits: next,
          sentLabels: j.sentLabels + labels,
          uncertain: () => null,
          error: () => null,
        );
      });

  static int _inside(int? unit, UncertainRange u) {
    if (unit == null || unit < u.from || unit > u.end) {
      throw RangeError.range(unit ?? -1, u.from, u.end, 'fromUnit');
    }
    return unit;
  }

  /// Drops finished jobs from the list.
  Future<void> clearFinished() async {
    _jobs.removeWhere((j) => j.state.finished);
    await _save();
  }

  /// Time left for a printing job, from its recent chunks. An estimate:
  /// null until one chunk has been timed.
  Duration? eta(String id) {
    final j = job(id), r = _rates[id];
    if (j == null || r == null || r.units == 0) return null;
    return r.elapsed * (j.remainingUnits / r.units);
  }

  /// Completes when no printer has work running (tests, shutdown).
  Future<void> idle() async {
    while (_drains.isNotEmpty) {
      await Future.wait(_drains.values.toList());
    }
  }

  Future<void> dispose() async {
    await idle();
    await _changes.close();
  }

  // ---------------------------------------------------------------------

  Future<void> _change(String id, QueueJob? Function(QueueJob j) f) async {
    final i = _jobs.indexWhere((j) => j.id == id);
    if (i < 0) return;
    final next = f(_jobs[i]);
    if (next != null) {
      _jobs[i] = next.copyWith(updatedAt: _now());
      await _save();
    }
    _kick();
  }

  void _kick() {
    final printers = {
      for (final j in _jobs)
        if (j.state == QueueJobState.pending) j.printerId,
    };
    for (final p in printers) {
      if (_drains.containsKey(p)) continue;
      _drains[p] = _drain(p).whenComplete(() {
        _drains.remove(p);
        _kick();
      });
    }
  }

  Future<void> _drain(String printerId) async {
    while (true) {
      final next = _jobs.where((j) => j.printerId == printerId && j.state == QueueJobState.pending);
      if (next.isEmpty) return;
      await _run(next.first.id);
    }
  }

  Future<void> _run(String id) async {
    _set(id, (j) => j.copyWith(state: QueueJobState.printing));
    await _save();
    final QueueChunkSource source;
    try {
      source = await sourceFor(job(id)!);
    } on Object catch (e) {
      return _fail(id, '$e', null);
    }
    _rates[id] = QueueRate();
    while (true) {
      final j = job(id)!;
      final req = _requests.remove(id);
      if (req != null) {
        _set(id, (j) => j.copyWith(state: req));
        return _save();
      }
      if (j.sentUnits >= j.totalUnits) {
        _set(id, (j) => j.copyWith(state: QueueJobState.done));
        return _save();
      }
      final n = min(j.chunkUnits, j.remainingUnits);
      final watch = Stopwatch()..start();
      QueueChunk chunk;
      try {
        chunk = await source.chunk(j.sentUnits, n);
      } on Object catch (e) {
        return _fail(id, '$e', null); // nothing was sent for this chunk
      }
      final doubt = UncertainRange(j.sentUnits, n, labels: chunk.labels);
      _set(id, (j) => j.copyWith(uncertain: () => doubt)); // in flight
      await _save();
      try {
        await sender.send(job(id)!, chunk);
      } on QueueSendException catch (e) {
        return _fail(id, e.message, e.sent == SentAmount.none ? null : doubt);
      } on Object catch (e) {
        return _fail(id, '$e', doubt);
      }
      _set(
        id,
        (j) => j.copyWith(
          sentUnits: j.sentUnits + n,
          sentLabels: j.sentLabels + chunk.labels,
          skippedUnits: j.skippedUnits + chunk.skippedUnits,
          uncertain: () => null,
        ),
      );
      _rates[id]!.add(n, watch.elapsed);
      await _save();
    }
  }

  Future<void> _fail(String id, String error, UncertainRange? doubt) {
    _requests.remove(id);
    _set(
      id,
      (j) => j.copyWith(state: QueueJobState.failed, error: () => error, uncertain: () => doubt),
    );
    return _save();
  }

  void _set(String id, QueueJob Function(QueueJob j) f) {
    final i = _jobs.indexWhere((j) => j.id == id);
    if (i >= 0) _jobs[i] = f(_jobs[i]).copyWith(updatedAt: _now());
  }

  Future<void> _save() async {
    await store.saveAll(_jobs);
    if (!_changes.isClosed) _changes.add(null);
  }
}
