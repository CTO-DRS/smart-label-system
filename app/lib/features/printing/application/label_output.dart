import 'dart:typed_data';

import 'package:sls_printing/sls_printing.dart';

import '../../../data/repositories/printer_repository.dart';

/// Builds the OS print path for a printer ([PrinterLanguage.systemDriver]).
typedef SystemPrinterFactory = SystemLabelPrinter Function(PrinterInfo p);

/// Planner mode for [setup]: languages without native commands (and the
/// system driver) are always planned as one full-label bitmap.
PlanMode planModeFor(PrinterSetup setup, PlanMode requested) =>
    capabilitiesOf(setup.info.language).rasterOnly ? PlanMode.fullRaster : requested;

/// The bytes for one job in the printer's language. For the system driver
/// (which sends images, not bytes) this is the packed 1-bit labels, kept so
/// every job has a payload hash in the log.
Uint8List encodeForPrinter(
  PrinterSetup setup,
  List<PrintPlan> plans, {
  int copies = 1,
  List<int>? copiesPerPlan,
}) {
  final encoder = encoderFor(setup.info.language);
  if (encoder != null) {
    return encoder.encode(plans, setup.profile, copies: copies, copiesPerPlan: copiesPerPlan);
  }
  final counts = resolveCopies(plans, copies, copiesPerPlan);
  final out = BytesBuilder(copy: false);
  for (var i = 0; i < plans.length; i++) {
    final bits = composeLabel(plans[i]).bits;
    for (var c = 0; c < counts[i]; c++) {
      out.add(bits);
    }
  }
  return out.takeBytes();
}

/// One page per plan (with its copies) at the label size.
List<SystemPrintPage> systemPagesFor(PrinterSetup setup, List<PrintPlan> plans, List<int> copies) =>
    [
      for (var i = 0; i < plans.length; i++)
        SystemPrintPage(
          bitmap: composeLabel(plans[i]),
          widthHmm: setup.profile.widthHmm,
          heightHmm: setup.profile.heightHmm,
          dpi: plans[i].dpi,
          copies: copies[i],
        ),
    ];

/// Sends a planned job: raw bytes through the transport, or rendered pages
/// through the OS driver for the system-driver language.
Future<void> deliverJob({
  required PrinterSetup setup,
  required List<PrintPlan> plans,
  required Uint8List bytes,
  required List<int> copies,
  required PrinterTransport Function(PrinterInfo p) transportFor,
  required SystemPrinterFactory systemPrinterFor,
}) async {
  if (setup.info.language == PrinterLanguage.systemDriver) {
    await systemPrinterFor(setup.info).printPages(systemPagesFor(setup, plans, copies));
  } else {
    await sendAll(transportFor(setup.info), bytes);
  }
}
