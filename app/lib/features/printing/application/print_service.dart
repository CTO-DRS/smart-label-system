import 'dart:typed_data';

import 'package:crypto/crypto.dart';
import 'package:sls_core/sls_core.dart';
import 'package:sls_layout/sls_layout.dart';
import 'package:sls_printing/sls_printing.dart';
import 'package:uuid/uuid.dart';

import '../../../data/repositories/audit_repository.dart';
import '../../../data/repositories/design_repository.dart';
import '../../../data/repositories/print_job_repository.dart';
import '../../../data/repositories/printer_repository.dart';
import 'label_output.dart';
import 'test_label.dart';

/// Everything the print preview shows, plus the exact bytes that would be
/// sent.
class PreparedJob {
  PreparedJob({
    required this.setup,
    required this.source,
    this.revisionNo,
    required this.document,
    required this.plan,
    required this.preview,
    required this.bytes,
    required this.copies,
  });

  final PrinterSetup setup;

  /// The design as stored (bindings intact); [document] is the merged copy.
  final LabelDocument source;

  /// Set for reprints: the revision that was printed originally.
  final int? revisionNo;
  final LabelDocument document;
  final PrintPlan plan;

  /// What the printer will produce, as 1-bit dots: the bitmap blocks plus a
  /// rendering of the native elements (whose glyphs/bars the printer itself
  /// draws, so their exact shape can differ slightly).
  final MonoBitmap preview;
  final Uint8List bytes;
  final int copies;

  String get sha256Hex => sha256.convert(bytes).toString();
}

/// Turns a design into printer bytes and sends them. Steps: merge (no data
/// source yet: empty record) → plan (native vs bitmap) → rasterize → encode
/// (the printer's [LabelEncoder]) → transport, or the OS driver for the
/// system-driver language → log.
class PrintService {
  PrintService({
    required this.designs,
    required this.jobs,
    required this.printers,
    required this.audit,
    required this.rasterizerFor,
    required this.transportFor,
    SystemPrinterFactory? systemPrinterFor,
  }) : systemPrinterFor = systemPrinterFor ?? _noSystemPrinter;

  static SystemLabelPrinter _noSystemPrinter(PrinterInfo p) =>
      throw TransportException('no system printer for ${p.displayName}');

  final DesignRepository designs;
  final PrintJobRepository jobs;
  final PrinterRepository printers;
  final AuditRepository audit;
  final Future<LabelRasterizer> Function(LabelDocument doc) rasterizerFor;
  final PrinterTransport Function(PrinterInfo p) transportFor;
  final SystemPrinterFactory systemPrinterFor;

  Future<PreparedJob> prepare(
    LabelDocument doc,
    PrinterSetup setup, {
    int copies = 1,
    PlanMode mode = PlanMode.auto,
    PrinterProfile? profileOverride,
    int? revisionNo,
  }) async {
    final profile = profileOverride ?? setup.profile;
    final merged = MergeEngine.merge(doc, const {}).document;
    final rasterizer = await rasterizerFor(merged);
    final planner = PrintPlanner(
      printer: setup.info,
      profile: profile,
      mode: mode, // the planner forces full raster for raster-only languages
    );
    final plan = await planner.plan(merged, rasterizer);
    final full = await rasterizer.rasterize(merged, dpi: setup.info.dpi);
    final bytes = encodeForPrinter(PrinterSetup(setup.info, profile, isDefault: setup.isDefault), [
      plan,
    ], copies: copies);
    return PreparedJob(
      setup: PrinterSetup(setup.info, profile, isDefault: setup.isDefault),
      source: doc,
      revisionNo: revisionNo,
      document: merged,
      plan: plan,
      preview: _preview(plan, full, profile),
      bytes: bytes,
      copies: copies,
    );
  }

  /// Label-sized bitmap as the printer will lay it out (offsets applied).
  static MonoBitmap _preview(PrintPlan plan, MonoBitmap full, PrinterProfile p) {
    final out = MonoBitmap(plan.widthDots, plan.heightDots);
    out.blitOr(full, p.offsetXDots, p.offsetYDots);
    return out;
  }

  /// Saves a manual revision (so the reprint source cannot be pruned), logs
  /// the job, sends it and records the outcome. Returns the job id.
  Future<String> printDesign(PreparedJob job) async {
    final rev = job.revisionNo ?? await designs.save(job.source, reason: RevisionReason.manual);
    final id = const Uuid().v4();
    await jobs.start(
      id: id,
      designId: job.document.id,
      revisionNo: rev,
      printerId: job.setup.info.id,
      profile: job.setup.profile,
      copies: job.copies,
    );
    try {
      await deliverJob(
        setup: job.setup,
        plans: [job.plan],
        bytes: job.bytes,
        copies: [job.copies],
        transportFor: transportFor,
        systemPrinterFor: systemPrinterFor,
      );
      await jobs.finish(
        id,
        status: PrintStatus.done,
        path: job.plan.path,
        payloadSha256: job.sha256Hex,
      );
    } on Object catch (e) {
      await jobs.finish(id, status: PrintStatus.failed, path: job.plan.path, error: '$e');
      rethrow;
    }
    return id;
  }

  /// Rebuilds a logged job from its stored revision and profile snapshot.
  Future<PreparedJob> prepareReprint(PrintJobView j) async {
    final setup = await printers.get(j.printerId ?? '');
    if (setup == null) throw StateError('printer of job ${j.id} no longer exists');
    final doc = await designs.loadRevision(j.designId, j.revisionNo);
    return prepare(
      doc,
      setup,
      copies: j.copies,
      profileOverride: j.profile,
      revisionNo: j.revisionNo,
    );
  }

  /// Prints the calibration/test label for [setup] in its own language (or
  /// through the system driver) without logging a print job.
  Future<void> sendTestLabel(PrinterSetup setup) async {
    final job = await prepare(buildTestLabel(setup.profile, setup.info), setup);
    try {
      await deliverJob(
        setup: setup,
        plans: [job.plan],
        bytes: job.bytes,
        copies: const [1],
        transportFor: transportFor,
        systemPrinterFor: systemPrinterFor,
      );
      await audit.append('printer.test_label', 'printer', setup.info.id, {
        'language': setup.info.language.name,
        'bytes': job.bytes.length,
      });
    } on Object catch (e) {
      await audit.append('printer.test_label.failed', 'printer', setup.info.id, {'error': '$e'});
      rethrow;
    }
  }

  /// Sends raw setup/utility bytes (test label, `xa`, `U`) without a design.
  Future<void> sendUtility(PrinterSetup setup, Uint8List bytes, String action) async {
    try {
      await sendAll(transportFor(setup.info), bytes);
      await audit.append('printer.$action', 'printer', setup.info.id, {'bytes': bytes.length});
    } on Object catch (e) {
      await audit.append('printer.$action.failed', 'printer', setup.info.id, {'error': '$e'});
      rethrow;
    }
  }
}

/// `xa` AutoSense (EPL Programming Guide p.167).
Uint8List epl2AutoSenseBytes() =>
    (Epl2Builder()
          ..lineFeed()
          ..autoSense())
        .takeBytes();

/// `U` configuration label (p.148).
Uint8List epl2ConfigLabelBytes() =>
    (Epl2Builder()
          ..lineFeed()
          ..printConfiguration())
        .takeBytes();
