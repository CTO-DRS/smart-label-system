import 'package:meta/meta.dart';

import 'sync_record.dart';

/// Result of [mergeRecords]: what this device must write (remote winners,
/// tombstones included) and what the other side lacks.
@immutable
class MergeResult {
  const MergeResult({
    required this.apply,
    required this.send,
    required this.conflicts,
    required this.unchanged,
  });

  /// Remote records that win: write them here (delete for tombstones).
  final List<SyncRecord> apply;

  /// Local records that win or the remote lacks: give them to the other side.
  final List<SyncRecord> send;

  /// Keys changed on both sides from the same version (concurrent edits);
  /// already resolved by the last-writer-wins order, listed for the user.
  final List<String> conflicts;
  final int unchanged;

  bool get isEmpty => apply.isEmpty && send.isEmpty;
}

/// Merges two sets of records, last writer wins per record
/// ([SyncRecord.compareTo]). Pure and symmetric: merging A with B and B with
/// A pick the same winner for every key, and merging again changes nothing.
MergeResult mergeRecords(Iterable<SyncRecord> local, Iterable<SyncRecord> remote) {
  final mine = {for (final r in local) r.key: r};
  final theirs = <String, SyncRecord>{};
  for (final r in remote) {
    final seen = theirs[r.key];
    if (seen == null || r.compareTo(seen) > 0) theirs[r.key] = r;
  }
  final apply = <SyncRecord>[], send = <SyncRecord>[], conflicts = <String>[];
  var unchanged = 0;
  for (final r in theirs.values) {
    final m = mine[r.key];
    if (m == null) {
      apply.add(r);
    } else if (m.sameAs(r)) {
      unchanged++;
    } else {
      if (m.version == r.version && m.hash != r.hash) conflicts.add(r.key);
      m.compareTo(r) < 0 ? apply.add(r) : send.add(m);
    }
  }
  for (final m in mine.values) {
    if (!theirs.containsKey(m.key)) send.add(m);
  }
  int byKey(SyncRecord a, SyncRecord b) => a.key.compareTo(b.key);
  return MergeResult(
    apply: apply..sort(byKey),
    send: send..sort(byKey),
    conflicts: conflicts..sort(),
    unchanged: unchanged,
  );
}
