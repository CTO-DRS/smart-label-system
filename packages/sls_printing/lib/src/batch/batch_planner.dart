import 'package:meta/meta.dart';
import 'package:sls_core/sls_core.dart';
import 'package:sls_layout/sls_layout.dart';

import '../planner/plan.dart';
import '../planner/print_planner.dart';
import 'batch_plan.dart';

/// What to print from a data set.
@immutable
class BatchOptions {
  const BatchOptions({
    this.copies = 1,
    this.copiesField,
    this.from,
    this.to,
    this.maxLabels = 10000,
    this.sequenceStart = 0,
  });

  /// Copies of every record, or the multiplier when [copiesField] is set.
  final int copies;

  /// Field holding a per-record copy count (e.g. `qty`); its value × [copies].
  final String? copiesField;

  /// 1-based inclusive record range; `null` = from the first / to the last.
  final int? from;
  final int? to;

  /// Refuse batches larger than this many physical labels.
  final int maxLabels;

  /// `$seq` of the first label; lets the print queue plan a long batch one
  /// chunk of records at a time with the same numbering.
  final int sequenceStart;
}

class BatchException implements Exception {
  BatchException(this.code, [this.detail]);
  final String code;
  final String? detail;
  @override
  String toString() => 'BatchException($code${detail == null ? '' : ': $detail'})';
}

/// Plans "N records × copies": merges every record (and every copy when the
/// template varies per copy), checks each merged label with the Phase 2
/// [PrintPlanner] (`decide` + image-buffer and bitmap-size estimate), and
/// lists the labels to send. Pure Dart: no rendering happens here.
abstract final class BatchPlanner {
  static BatchPlan plan({
    required LabelDocument template,
    required List<Map<String, Object?>> records,
    required PrintPlanner planner,
    BatchOptions options = const BatchOptions(),
    DateTime? now,
  }) {
    if (options.copies < 1 || options.copies > 10000) {
      throw BatchException('copies.range', '${options.copies}');
    }
    final t = now ?? DateTime.now();
    final first = (options.from ?? 1).clamp(1, records.length + 1) - 1;
    final last = (options.to ?? records.length).clamp(0, records.length);
    final perCopy = MergeEngine.variesPerCopy(template);
    final plans = <RecordPlan>[];
    final labels = <BatchLabel>[];
    var seq = options.sequenceStart;
    for (var i = first; i < last; i++) {
      final rec = records[i];
      final copies = _copies(rec, options);
      if (copies == null) {
        plans.add(
          RecordPlan(
            recordIndex: i,
            status: RecordStatus.invalid,
            copies: 0,
            error: 'copies.invalid',
          ),
        );
        continue;
      }
      if (copies == 0) {
        plans.add(RecordPlan(recordIndex: i, status: RecordStatus.skipped, copies: 0));
        continue;
      }
      MergeResult m(int copy) => MergeEngine.merge(
        template,
        rec,
        context: MergeContext(
          recordIndex: i,
          copyIndex: copy,
          sequence: seq + copy,
          recordCount: records.length,
          now: t,
        ),
      );
      final merged = m(0);
      if (!merged.isClean) {
        plans.add(
          RecordPlan(
            recordIndex: i,
            status: RecordStatus.invalid,
            copies: copies,
            merged: merged.document,
            issues: merged.issues,
          ),
        );
        continue;
      }
      final List<ElementDecision> decisions;
      try {
        decisions = planner.decide(merged.document);
      } on PlanningException catch (e) {
        plans.add(
          RecordPlan(
            recordIndex: i,
            status: RecordStatus.blocked,
            copies: copies,
            merged: merged.document,
            error: e.code,
          ),
        );
        continue;
      }
      final rasterBytes = planner.rasterPayloadBytes(merged.document, decisions);
      if (rasterBytes > planner.memoryBytes) {
        plans.add(
          RecordPlan(
            recordIndex: i,
            status: RecordStatus.blocked,
            copies: copies,
            merged: merged.document,
            error: 'memory.raster_payload',
          ),
        );
        continue;
      }
      if (seq - options.sequenceStart + copies > options.maxLabels) {
        throw BatchException('batch.too_large', '> ${options.maxLabels} labels');
      }
      final extra = <MergeIssue>[];
      if (perCopy) {
        labels.add(
          BatchLabel(
            recordIndex: i,
            copyIndex: 0,
            sequence: seq,
            printerCopies: 1,
            document: merged.document,
          ),
        );
        for (var c = 1; c < copies; c++) {
          final mc = m(c);
          extra.addAll(mc.issues);
          labels.add(
            BatchLabel(
              recordIndex: i,
              copyIndex: c,
              sequence: seq + c,
              printerCopies: 1,
              document: mc.document,
            ),
          );
        }
      } else {
        labels.add(
          BatchLabel(
            recordIndex: i,
            copyIndex: 0,
            sequence: seq,
            printerCopies: copies,
            document: merged.document,
          ),
        );
      }
      if (extra.isNotEmpty) {
        // A later copy failed (e.g. a serial that overflows a GTIN): drop
        // the whole record rather than print a partial run.
        labels.removeWhere((l) => l.recordIndex == i);
        plans.add(
          RecordPlan(
            recordIndex: i,
            status: RecordStatus.invalid,
            copies: copies,
            merged: merged.document,
            issues: extra,
          ),
        );
        continue;
      }
      seq += copies;
      plans.add(
        RecordPlan(
          recordIndex: i,
          status: RecordStatus.ok,
          copies: copies,
          merged: merged.document,
          path: pathOf(decisions),
          rasterBytes: rasterBytes,
        ),
      );
    }
    return BatchPlan(
      records: plans,
      labels: labels,
      perCopyMerge: perCopy,
      memoryBytes: planner.memoryBytes,
    );
  }

  static int? _copies(Map<String, Object?> rec, BatchOptions o) {
    final f = o.copiesField;
    if (f == null) return o.copies;
    final raw = MergeEngine.lookupField(rec, f);
    if (raw == null) return null;
    final s = normalizeDigits(MergeEngine.stringify(raw).trim());
    if (s.isEmpty) return null;
    final n =
        int.tryParse(s) ??
        double.tryParse(s)?.let((d) => d == d.truncateToDouble() ? d.toInt() : null);
    if (n == null || n < 0 || n > 10000) return null;
    return n * o.copies;
  }
}

extension _Let<T> on T {
  R let<R>(R Function(T) f) => f(this);
}
