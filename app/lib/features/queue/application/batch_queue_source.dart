import 'dart:typed_data';

import 'package:sls_core/sls_core.dart';
import 'package:sls_printing/sls_printing.dart';

import '../../../data/repositories/printer_repository.dart';
import '../../printing/application/label_output.dart';

/// What a queued batch needs to rebuild its labels after a restart.
/// One unit is one data row (or the single sample record without data).
class BatchQueueSpec {
  const BatchQueueSpec({
    required this.designId,
    this.sourceId,
    this.start = 0,
    this.copies = 1,
    this.copiesField,
  });
  final String designId;
  final String? sourceId;

  /// 0-based first row of the range; unit `u` is row `start + u`.
  final int start;
  final int copies;
  final String? copiesField;

  Map<String, Object?> toJson() => {
    'kind': 'batch',
    'designId': designId,
    'sourceId': sourceId,
    'start': start,
    'copies': copies,
    'copiesField': copiesField,
  };

  static BatchQueueSpec fromJson(Map<String, Object?> j) => BatchQueueSpec(
    designId: j['designId']! as String,
    sourceId: j['sourceId'] as String?,
    start: (j['start'] as num?)?.toInt() ?? 0,
    copies: (j['copies'] as num?)?.toInt() ?? 1,
    copiesField: j['copiesField'] as String?,
  );
}

/// How a chunk reaches the printer: raw bytes, or pages for the OS driver.
class QueueDelivery {
  const QueueDelivery(this.printer, [this.pages]);
  final PrinterInfo printer;
  final List<SystemPrintPage>? pages;
}

/// Plans, renders and encodes one chunk of rows at a time with the same
/// planner, rasterizer and encoders as a direct batch print. Only the rows'
/// data stays in memory; labels exist for one chunk.
class BatchQueueSource implements QueueChunkSource {
  BatchQueueSource({
    required this.template,
    required this.records,
    required this.setup,
    required this.spec,
    required this.rasterizerFor,
    required this.now,
  }) : planner = PrintPlanner(
         printer: setup.info,
         profile: setup.profile,
         mode: planModeFor(setup, PlanMode.auto),
       );

  final LabelDocument template;
  final List<Map<String, Object?>> records;
  final PrinterSetup setup;
  final BatchQueueSpec spec;
  final Future<LabelRasterizer> Function(LabelDocument doc) rasterizerFor;

  /// The job's creation time, so `$now` is the same in every chunk.
  final DateTime now;
  final PrintPlanner planner;

  /// `$seq` at the start of a unit, learnt as chunks are planned.
  final Map<int, int> _seqAt = {0: 0};

  BatchPlan _plan(int from, int count, int seq) => BatchPlanner.plan(
    template: template,
    records: records,
    planner: planner,
    now: now,
    options: BatchOptions(
      copies: spec.copies,
      copiesField: spec.copiesField,
      from: spec.start + from + 1,
      to: spec.start + from + count,
      maxLabels: 1 << 30,
      sequenceStart: seq,
    ),
  );

  /// `$seq` before [unit]: replans earlier rows (no rendering) in slices
  /// when the queue resumes a job this source has not seen.
  int _seqFor(int unit) {
    final known = _seqAt.keys.where((k) => k <= unit).reduce((a, b) => a > b ? a : b);
    var seq = _seqAt[known]!;
    for (var u = known; u < unit; u += 500) {
      final n = (unit - u).clamp(0, 500);
      seq += _plan(u, n, seq).totalLabels;
      _seqAt[u + n] = seq;
    }
    return seq;
  }

  @override
  Future<QueueChunk> chunk(int from, int count) async {
    final seq = _seqFor(from);
    final plan = _plan(from, count, seq);
    _seqAt[from + count] = seq + plan.totalLabels;
    final plans = <PrintPlan>[];
    for (final l in plan.labels) {
      plans.add(await planner.plan(l.document, await rasterizerFor(l.document)));
    }
    final copies = [for (final l in plan.labels) l.printerCopies];
    final system = setup.info.language == PrinterLanguage.systemDriver;
    return QueueChunk(
      bytes: plans.isEmpty ? Uint8List(0) : encodeForPrinter(setup, plans, copiesPerPlan: copies),
      labels: plan.totalLabels,
      skippedUnits: count - plan.count(RecordStatus.ok),
      payload: QueueDelivery(setup.info, system ? systemPagesFor(setup, plans, copies) : null),
    );
  }
}

/// Sends a chunk the way [deliverJob] does. A driver failure leaves the
/// chunk in doubt: the spooler may already hold some pages.
class AppQueueSender implements QueueSender {
  AppQueueSender({required this.transportFor, required this.systemPrinterFor});
  final PrinterTransport Function(PrinterInfo p) transportFor;
  final SystemPrinterFactory systemPrinterFor;

  @override
  Future<void> send(QueueJob job, QueueChunk chunk) async {
    final d = chunk.payload! as QueueDelivery;
    if (d.pages != null) {
      if (d.pages!.isEmpty) return;
      try {
        await systemPrinterFor(d.printer).printPages(d.pages!, jobName: job.title);
      } on Object catch (e) {
        throw QueueSendException('$e', SentAmount.unknown);
      }
      return;
    }
    await TransportQueueSender((_) => transportFor(d.printer)).send(job, chunk);
  }
}
