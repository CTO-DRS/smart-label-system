import 'package:sls_core/sls_core.dart';
import 'package:sls_lan/sls_lan.dart';
import 'package:sls_printing/sls_printing.dart';

import '../../../data/repositories/audit_repository.dart';
import '../../../data/repositories/printer_repository.dart';
import '../../printing/application/label_output.dart';

/// The host side of «مضيف طباعة»: offers this PC's printers and prints a
/// label a phone already rendered, through the same encoders, transports
/// and OS driver as a local print (always as one full-label bitmap).
class LanJobPrinter implements LanHostDelegate {
  LanJobPrinter({
    required this.printersRepo,
    required this.audit,
    required this.transportFor,
    required this.systemPrinterFor,
  });

  final PrinterRepository printersRepo;
  final AuditRepository audit;
  final PrinterTransport Function(PrinterInfo p) transportFor;
  final SystemPrinterFactory systemPrinterFor;

  static LanPrinter toLan(PrinterSetup s) => LanPrinter(
    id: s.info.id,
    name: s.info.displayName,
    dpi: s.info.dpi,
    maxWidthDots: s.info.maxWidthDots,
    isDefault: s.isDefault,
  );

  @override
  Future<List<LanPrinter>> printers() async => [for (final s in await printersRepo.all()) toLan(s)];

  @override
  Future<void> print(LanJob job) async {
    final setup = await printersRepo.get(job.printerId);
    if (setup == null) throw const LanException(LanError.unknownPrinter);
    if (job.dpi != setup.info.dpi) {
      throw LanException(
        LanError.badJob,
        'rendered at ${job.dpi} dpi, printer is ${setup.info.dpi}',
      );
    }
    final plan = await planReceived(job, setup);
    final bytes = encodeForPrinter(setup, [plan], copies: job.copies);
    try {
      await deliverJob(
        setup: setup,
        plans: [plan],
        bytes: bytes,
        copies: [job.copies],
        transportFor: transportFor,
        systemPrinterFor: systemPrinterFor,
      );
      await audit.append('lan.job', 'printer', setup.info.id, {
        'copies': job.copies,
        'bytes': bytes.length,
      });
    } on Object catch (e) {
      await audit.append('lan.job.failed', 'printer', setup.info.id, {'error': '$e'});
      rethrow;
    }
  }

  /// A full-raster plan whose single bitmap is the received label. The
  /// label is a blank document of the received size so the planner applies
  /// the printer's media size, offsets and head-width checks as usual.
  static Future<PrintPlan> planReceived(LanJob job, PrinterSetup setup) {
    final doc = LabelDocument(
      id: 'lan',
      name: job.name,
      canvas: LabelCanvas(width: job.widthHmm, height: job.heightHmm),
      elements: [
        TextElement(
          ElementCommon(
            id: 'lan-label',
            name: 'lan',
            frame: Frame(x: 0, y: 0, width: job.widthHmm, height: job.heightHmm),
          ),
          text: '',
        ),
      ],
    );
    final planner = PrintPlanner(
      printer: setup.info,
      profile: setup.profile,
      mode: PlanMode.fullRaster,
    );
    return planner.plan(doc, ReceivedRasterizer(job));
  }
}

/// Returns the phone's bitmap, padded or cut to the size the planner asks
/// for (rounding can differ by a dot).
class ReceivedRasterizer implements LabelRasterizer {
  ReceivedRasterizer(this.job);
  final LanJob job;

  @override
  Future<MonoBitmap> rasterize(
    LabelDocument document, {
    required int dpi,
    Set<String>? only,
  }) async {
    final w = hmmToDots(document.canvas.width, dpi), h = hmmToDots(document.canvas.height, dpi);
    final out = MonoBitmap(w, h);
    out.blitOr(MonoBitmap(job.widthDots, job.heightDots, job.bits), 0, 0);
    return out;
  }
}
