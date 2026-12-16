import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../app/providers.dart';
import '../../../data/repositories/print_job_repository.dart';
import '../../../data/repositories/printer_repository.dart';
import 'flutter_rasterizer.dart';
import 'print_service.dart';
import 'transport_factory.dart' as tf;

final printerRepositoryProvider = Provider<PrinterRepository>(
  (ref) => PrinterRepository(ref.watch(databaseProvider), ref.watch(auditRepositoryProvider)),
);

final printJobRepositoryProvider = Provider<PrintJobRepository>(
  (ref) => PrintJobRepository(ref.watch(databaseProvider), ref.watch(auditRepositoryProvider)),
);

final printersProvider = StreamProvider<List<PrinterSetup>>(
  (ref) => ref.watch(printerRepositoryProvider).watchAll(),
);

final printJobsProvider = StreamProvider<List<PrintJobView>>(
  (ref) => ref.watch(printJobRepositoryProvider).watchRecent(),
);

/// Overridable in tests (fake transport / rasterizer).
final printServiceProvider = Provider<PrintService>(
  (ref) => PrintService(
    designs: ref.watch(designRepositoryProvider),
    jobs: ref.watch(printJobRepositoryProvider),
    printers: ref.watch(printerRepositoryProvider),
    audit: ref.watch(auditRepositoryProvider),
    rasterizerFor: (doc) async =>
        FlutterLabelRasterizer(images: await decodeAssets(ref.read(assetRepositoryProvider), doc)),
    transportFor: tf.transportFor,
    systemPrinterFor: tf.systemPrinterFor,
  ),
);
