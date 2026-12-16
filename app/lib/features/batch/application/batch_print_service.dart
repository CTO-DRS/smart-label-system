import 'package:crypto/crypto.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:sls_core/sls_core.dart';
import 'package:sls_printing/sls_printing.dart';
import 'package:uuid/uuid.dart';

import '../../../app/providers.dart';
import '../../../data/repositories/design_repository.dart';
import '../../../data/repositories/print_job_repository.dart';
import '../../../data/repositories/printer_repository.dart';
import '../../printing/application/flutter_rasterizer.dart';
import '../../printing/application/label_output.dart';
import '../../printing/application/printing_providers.dart';
import '../../printing/application/transport_factory.dart' as tf;

/// Progress of a running batch.
typedef BatchProgress = void Function(int job, int jobs, int labelsSent);

/// Prints a [BatchPlan] as a series of print jobs (default 50 labels each).
/// Each job is planned per label with the Phase 2 planner, encoded once,
/// logged in `print_jobs` with its record links in `print_job_items`, and
/// sent. A failed job stops the batch; earlier jobs stay logged as done.
class BatchPrintService {
  BatchPrintService({
    required this.designs,
    required this.jobs,
    required this.rasterizerFor,
    required this.transportFor,
    SystemPrinterFactory? systemPrinterFor,
  }) : systemPrinterFor = systemPrinterFor ?? _noSystemPrinter;

  static SystemLabelPrinter _noSystemPrinter(PrinterInfo p) =>
      throw TransportException('no system printer for ${p.displayName}');

  final DesignRepository designs;
  final PrintJobRepository jobs;
  final Future<LabelRasterizer> Function(LabelDocument doc) rasterizerFor;
  final PrinterTransport Function(PrinterInfo p) transportFor;
  final SystemPrinterFactory systemPrinterFor;

  Future<int> run({
    required LabelDocument template,
    required BatchPlan plan,
    required PrinterSetup setup,
    PlanMode mode = PlanMode.auto,
    String? sourceId,
    List<int>? recordIds,
    int labelsPerJob = 50,
    BatchProgress? onProgress,
  }) async {
    if (plan.labels.isEmpty) throw StateError('nothing to print');
    final rev = await designs.save(template, reason: RevisionReason.manual);
    final planner = PrintPlanner(
      printer: setup.info,
      profile: setup.profile,
      mode: mode, // the planner forces full raster for raster-only languages
    );
    final chunks = plan.jobs(maxLabels: labelsPerJob);
    PrinterTransport? transport;
    var sent = 0;
    for (var i = 0; i < chunks.length; i++) {
      final chunk = chunks[i];
      final plans = <PrintPlan>[];
      for (final l in chunk) {
        plans.add(await planner.plan(l.document, await rasterizerFor(l.document)));
      }
      final copies = [for (final l in chunk) l.printerCopies];
      final bytes = encodeForPrinter(setup, plans, copiesPerPlan: copies);
      final id = const Uuid().v4();
      final records = {for (final l in chunk) l.recordIndex};
      await jobs.start(
        id: id,
        designId: template.id,
        revisionNo: rev,
        printerId: setup.info.id,
        profile: setup.profile,
        copies: copies.fold(0, (a, b) => a + b),
        sourceId: sourceId,
        recordCount: records.length,
      );
      if (recordIds != null) {
        await jobs.addItems(id, [for (final r in records) recordIds[r]], 'sending');
      }
      final path = _path(plans);
      try {
        await deliverJob(
          setup: setup,
          plans: plans,
          bytes: bytes,
          copies: copies,
          transportFor: (p) => transport ??= transportFor(p),
          systemPrinterFor: systemPrinterFor,
        );
        await jobs.finish(
          id,
          status: PrintStatus.done,
          path: path,
          payloadSha256: sha256.convert(bytes).toString(),
        );
      } on Object catch (e) {
        await jobs.finish(id, status: PrintStatus.failed, path: path, error: '$e');
        rethrow;
      }
      sent += copies.fold(0, (a, b) => a + b);
      onProgress?.call(i + 1, chunks.length, sent);
    }
    return sent;
  }

  static PrintPath _path(List<PrintPlan> plans) {
    final paths = {for (final p in plans) p.path};
    return paths.length == 1 ? paths.first : PrintPath.hybrid;
  }
}

/// Overridable in tests (fake transport / rasterizer).
final batchPrintServiceProvider = Provider<BatchPrintService>(
  (ref) => BatchPrintService(
    designs: ref.watch(designRepositoryProvider),
    jobs: ref.watch(printJobRepositoryProvider),
    rasterizerFor: (doc) async =>
        FlutterLabelRasterizer(images: await decodeAssets(ref.read(assetRepositoryProvider), doc)),
    transportFor: tf.transportFor,
    systemPrinterFor: tf.systemPrinterFor,
  ),
);
