import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:sls_core/sls_core.dart';
import 'package:sls_import/sls_import.dart';
import 'package:sls_layout/sls_layout.dart';
import 'package:sls_printing/sls_printing.dart';

import '../../../app/providers.dart';
import '../../../data/repositories/printer_repository.dart';
import '../../data/application/data_import_service.dart';
import '../../printing/application/flutter_rasterizer.dart';
import '../../printing/application/label_output.dart';
import '../../printing/application/printing_providers.dart';
import '../../printing/application/transport_factory.dart' as tf;
import '../../../data/repositories/audit_repository.dart';
import '../../team/application/team_controller.dart';
import 'batch_queue_source.dart';

/// Where the queue is saved. Bootstrap overrides it with a JSON file in the
/// data folder; tests keep it in memory.
final queueStoreProvider = Provider<QueueStore>((ref) => MemoryQueueStore());

/// Rendering and sending for queued jobs (overridden in tests with fakes).
class QueueDeps {
  const QueueDeps({
    required this.rasterizerFor,
    required this.transportFor,
    required this.systemPrinterFor,
  });
  final Future<LabelRasterizer> Function(LabelDocument doc) rasterizerFor;
  final PrinterTransport Function(PrinterInfo p) transportFor;
  final SystemPrinterFactory systemPrinterFor;
}

final queueDepsProvider = Provider<QueueDeps>(
  (ref) => QueueDeps(
    rasterizerFor: (doc) async =>
        FlutterLabelRasterizer(images: await decodeAssets(ref.read(assetRepositoryProvider), doc)),
    transportFor: tf.transportFor,
    systemPrinterFor: tf.systemPrinterFor,
  ),
);

/// The app's print queue, loaded once (jobs left from the last run resume
/// or wait for the user, see [QueueEngine.init]).
final queueEngineProvider = FutureProvider<QueueEngine>((ref) async {
  final deps = ref.read(queueDepsProvider);
  final engine = QueueEngine(
    store: ref.read(queueStoreProvider),
    sender: AppQueueSender(
      transportFor: deps.transportFor,
      systemPrinterFor: deps.systemPrinterFor,
    ),
    sourceFor: (job) => _sourceFor(ref, deps, job),
  );
  await engine.init();
  _auditFinished(ref, engine);
  return engine;
});

/// Writes a line to the audit log when a queued job ends, in the name of
/// whoever queued it (ADR 0018).
void _auditFinished(Ref ref, QueueEngine engine) {
  final seen = {for (final j in engine.jobs) j.id: j.state};
  final sub = engine.changes.listen((_) async {
    for (final j in engine.jobs) {
      final before = seen[j.id];
      seen[j.id] = j.state;
      if (before == j.state ||
          !(j.state == QueueJobState.done || j.state == QueueJobState.failed)) {
        continue;
      }
      final audit = AuditRepository(ref.read(databaseProvider), actor: j.requestedBy);
      await audit.append('print.queue_${j.state.name}', 'queue_job', j.id, {
        'name': j.title,
        'labels': j.sentLabels,
        'approvedBy': ?j.approvedBy,
        'error': ?j.error,
      });
    }
  });
  ref.onDispose(sub.cancel);
}

Future<QueueChunkSource> _sourceFor(Ref ref, QueueDeps deps, QueueJob job) async {
  final spec = BatchQueueSpec.fromJson(job.spec);
  final template = await ref.read(designRepositoryProvider).load(spec.designId);
  if (template == null) throw StateError('design.missing');
  final setup = await ref.read(printerRepositoryProvider).get(job.printerId);
  if (setup == null) throw StateError('printer.missing');
  final records = <Map<String, Object?>>[];
  final id = spec.sourceId;
  if (id == null) {
    records.add(SampleData.recordFor(template));
  } else {
    final repo = ref.read(dataSourceRepositoryProvider);
    final s = await repo.get(id);
    if (s == null) throw StateError('source.missing');
    final mapping = s.mapping.columns.isNotEmpty
        ? s.mapping
        : ColumnMapper.suggest(MergeEngine.dataFields(template), s.columns);
    for (final r in await repo.records(id)) {
      records.add(mapping.recordFor(r));
    }
  }
  return BatchQueueSource(
    template: template,
    records: records,
    setup: setup,
    spec: spec,
    rasterizerFor: deps.rasterizerFor,
    now: job.createdAt,
  );
}

/// The jobs, updated on every queue change.
final queueJobsProvider = StreamProvider<List<QueueJob>>((ref) async* {
  final q = await ref.watch(queueEngineProvider.future);
  yield q.jobs;
  await for (final _ in q.changes) {
    yield q.jobs;
  }
});

/// Jobs not finished, for the badge on «الطابعات».
final queueOpenCountProvider = Provider<int>(
  (ref) => ref.watch(queueJobsProvider).value?.where((j) => !j.state.finished).length ?? 0,
);

/// Adds a batch to [setup]'s queue: rows `from..to` (1-based, inclusive) of
/// [rowCount], or the sample record when there is no data source.
Future<QueueJob> enqueueBatch(
  WidgetRef ref, {
  required LabelDocument template,
  required PrinterSetup setup,
  required int rowCount,
  String? sourceId,
  int? from,
  int? to,
  int copies = 1,
  String? copiesField,
  bool needsApproval = false,
}) async {
  final q = await ref.read(queueEngineProvider.future);
  final first = sourceId == null ? 1 : (from ?? 1).clamp(1, rowCount);
  final last = sourceId == null ? 1 : (to ?? rowCount).clamp(first, rowCount);
  final spec = BatchQueueSpec(
    designId: template.id,
    sourceId: sourceId,
    start: first - 1,
    copies: copies,
    copiesField: copiesField,
  );
  final requestedBy = ref.read(teamProvider).current?.name;
  final job = await q.enqueue(
    printerId: setup.info.id,
    title: template.name,
    totalUnits: last - first + 1,
    spec: spec.toJson(),
    needsApproval: needsApproval,
    requestedBy: requestedBy,
  );
  await ref.read(auditRepositoryProvider).append('print.queued', 'design', template.id, {
    'name': template.name,
    'rows': last - first + 1,
    'copies': copies,
    'printer': setup.info.displayName,
    if (needsApproval) 'awaiting': true,
  });
  return job;
}
