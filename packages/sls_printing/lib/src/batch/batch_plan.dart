import 'package:meta/meta.dart';
import 'package:sls_core/sls_core.dart';
import 'package:sls_layout/sls_layout.dart';

import '../model/print_request.dart';
import '../planner/plan.dart';

/// Why a record will not print.
enum RecordStatus {
  /// Merges cleanly and fits the printer.
  ok,

  /// Data problems (missing field, invalid bar code data, bad template).
  invalid,

  /// Zero copies requested for it (e.g. `qty` = 0).
  skipped,

  /// The planner refuses the label (too wide, image buffer).
  blocked,
}

/// The per-record check result.
@immutable
class RecordPlan {
  RecordPlan({
    required this.recordIndex,
    required this.status,
    required this.copies,
    this.merged,
    List<MergeIssue> issues = const [],
    this.error,
    this.path,
    this.rasterBytes = 0,
  }) : issues = List.unmodifiable(issues);

  /// 0-based index into the batch's records.
  final int recordIndex;
  final RecordStatus status;
  final int copies;

  /// The first copy as merged (preview); `null` when merging was skipped.
  final LabelDocument? merged;
  final List<MergeIssue> issues;

  /// Code of a copies or planning error (`copies.invalid`,
  /// `memory.image_buffer`, `label.too_wide` …).
  final String? error;

  /// Native / hybrid / raster as decided by the Phase 2 planner.
  final PrintPath? path;

  /// `GW` bitmap bytes this label sends (0 for all-native).
  final int rasterBytes;

  bool get printable => status == RecordStatus.ok;
}

/// One physical label (or a run of identical ones) to send.
@immutable
class BatchLabel {
  const BatchLabel({
    required this.recordIndex,
    required this.copyIndex,
    required this.sequence,
    required this.printerCopies,
    required this.document,
  });
  final int recordIndex;

  /// 0-based copy number; for identical copies the first one.
  final int copyIndex;

  /// 0-based label number over the batch.
  final int sequence;

  /// Copies the printer makes of [document] (`P n`); > 1 only when the
  /// template does not vary per copy.
  final int printerCopies;
  final LabelDocument document;
}

/// The whole batch: per-record checks, the labels to send and job chunks.
@immutable
class BatchPlan {
  BatchPlan({
    required List<RecordPlan> records,
    required List<BatchLabel> labels,
    required this.perCopyMerge,
    required this.memoryBytes,
  }) : records = List.unmodifiable(records),
       labels = List.unmodifiable(labels);

  final List<RecordPlan> records;
  final List<BatchLabel> labels;

  /// True when each copy was merged separately (template uses `$copy`,
  /// `$seq` or `$now`).
  final bool perCopyMerge;

  /// Printer image memory the plan was checked against.
  final int memoryBytes;

  int get totalLabels => labels.fold(0, (a, l) => a + l.printerCopies);
  int count(RecordStatus s) => records.where((r) => r.status == s).length;
  int get maxRasterBytes => records.fold(0, (m, r) => r.rasterBytes > m ? r.rasterBytes : m);
  bool get hasProblems =>
      records.any((r) => r.status == RecordStatus.invalid || r.status == RecordStatus.blocked);

  /// Splits [labels] into print jobs of at most [maxLabels] physical labels
  /// each (a run of printer copies is never split unless it alone exceeds
  /// the limit), so a long batch can be resumed from the failed job.
  List<List<BatchLabel>> jobs({int maxLabels = 50}) {
    if (maxLabels < 1) throw RangeError.value(maxLabels, 'maxLabels');
    final out = <List<BatchLabel>>[];
    var cur = <BatchLabel>[];
    var n = 0;
    for (final l in labels) {
      if (cur.isNotEmpty && n + l.printerCopies > maxLabels) {
        out.add(cur);
        cur = [];
        n = 0;
      }
      cur.add(l);
      n += l.printerCopies;
    }
    if (cur.isNotEmpty) out.add(cur);
    return out;
  }
}

/// Maps a planner decision list to the job path.
PrintPath pathOf(List<ElementDecision> d) {
  final raster = d.any((x) => x.path == ElementPath.raster);
  final native = d.any((x) => x.path == ElementPath.native);
  if (raster && native) return PrintPath.hybrid;
  return raster ? PrintPath.raster : PrintPath.native;
}
