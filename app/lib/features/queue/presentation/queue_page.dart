import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:sls_printing/sls_printing.dart';

import '../../../designsystem/components.dart';
import '../../../designsystem/tokens.dart';
import '../../../shared/l10n/gen/app_localizations.dart';
import '../../printing/application/printing_providers.dart';
import '../application/batch_queue_source.dart';
import '../application/queue_providers.dart';
import '../../lan/presentation/lan_errors.dart' show isolateSizes;
import '../../team/presentation/queue_approval.dart';
import 'uncertain_card.dart';

/// «طابور الطباعة»: jobs per printer with progress, an ETA estimate and
/// pause / resume / cancel / retry; a chunk in doubt asks the user first.
class QueuePage extends ConsumerWidget {
  const QueuePage({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l = AppLocalizations.of(context);
    final jobs = ref.watch(queueJobsProvider).value ?? const <QueueJob>[];
    final printers = {
      for (final p in ref.watch(printersProvider).value ?? const []) p.info.id: p.info.displayName,
    };
    final byPrinter = <String, List<QueueJob>>{};
    for (final j in jobs.reversed) {
      byPrinter.putIfAbsent(j.printerId, () => []).add(j);
    }
    return Scaffold(
      appBar: AppBar(
        title: Text(l.queueTitle),
        leading: IconButton(
          tooltip: MaterialLocalizations.of(context).backButtonTooltip,
          icon: const BackButtonIcon(),
          onPressed: () => context.go('/printers'),
        ),
        actions: [
          if (jobs.any((j) => j.state.finished))
            TextButton(
              key: const Key('queue-clear'),
              onPressed: () async => (await ref.read(queueEngineProvider.future)).clearFinished(),
              child: Text(l.queueClearFinished),
            ),
        ],
      ),
      body: jobs.isEmpty
          ? EmptyState(icon: Icons.queue_rounded, message: l.queueEmpty)
          : ListView(
              padding: const EdgeInsets.fromLTRB(SlsSpace.lg, SlsSpace.lg, SlsSpace.lg, 120),
              children: [
                for (final e in byPrinter.entries) ...[
                  SectionHeader(printers[e.key] ?? e.key),
                  for (final j in e.value) _JobCard(job: j),
                  const SizedBox(height: SlsSpace.md),
                ],
              ],
            ),
    );
  }
}

String stateText(AppLocalizations l, QueueJobState s) => switch (s) {
  QueueJobState.pending => l.queueStatePending,
  QueueJobState.printing => l.queueStatePrinting,
  QueueJobState.paused => l.queueStatePaused,
  QueueJobState.done => l.queueStateDone,
  QueueJobState.failed => l.queueStateFailed,
  QueueJobState.cancelled => l.queueStateCancelled,
  QueueJobState.awaitingApproval => l.queueStateAwaiting,
};

/// Unit → the row number the user sees in the data (1-based).
int rowOf(QueueJob j, int unit) => BatchQueueSpec.fromJson(j.spec).start + unit + 1;

class _JobCard extends ConsumerWidget {
  const _JobCard({required this.job});
  final QueueJob job;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l = AppLocalizations.of(context);
    final t = Theme.of(context);
    final q = ref.watch(queueEngineProvider).value;
    final eta = q?.eta(job.id);
    final req = q?.requested(job.id);
    Future<void> act(Future<void> Function(QueueEngine q) f) async =>
        f(await ref.read(queueEngineProvider.future));
    final s = job.state;
    final color = switch (s) {
      QueueJobState.failed => t.colorScheme.error,
      QueueJobState.done => t.colorScheme.primary,
      QueueJobState.awaitingApproval => t.colorScheme.tertiary,
      _ => t.colorScheme.onSurfaceVariant,
    };
    // Screen readers hear one summary per job, then its buttons (ADR 0019).
    return Semantics(
      container: true,
      explicitChildNodes: true,
      label: l.semQueueJob(
        isolateSizes(job.title),
        stateText(l, s),
        '${job.sentUnits}',
        '${job.totalUnits}',
      ),
      child: Card(
        key: Key('queue-job-${job.id}'),
        margin: const EdgeInsets.only(bottom: SlsSpace.sm),
        child: Padding(
          padding: const EdgeInsets.all(SlsSpace.md),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Row(
                children: [
                  Expanded(
                    child: Text(
                      isolateSizes(job.title),
                      style: t.textTheme.titleMedium,
                      overflow: TextOverflow.ellipsis,
                    ),
                  ),
                  Text(
                    stateText(l, s),
                    key: const Key('queue-state'),
                    style: t.textTheme.labelLarge?.copyWith(color: color),
                  ),
                ],
              ),
              const SizedBox(height: SlsSpace.sm),
              LinearProgressIndicator(
                value: job.fraction,
                semanticsLabel: stateText(l, s),
                semanticsValue: '${(job.fraction * 100).round()}%',
              ),
              const SizedBox(height: SlsSpace.xs),
              Text(
                l.queueProgress('${job.sentUnits}', '${job.totalUnits}', '${job.sentLabels}'),
                key: const Key('queue-progress'),
              ),
              if (s == QueueJobState.printing && eta != null)
                Text(
                  l.queueEta(_eta(l, eta)),
                  key: const Key('queue-eta'),
                  style: t.textTheme.bodySmall,
                ),
              if (job.skippedUnits > 0)
                Text(l.queueSkipped('${job.skippedUnits}'), style: t.textTheme.bodySmall),
              if (req != null)
                Text(req == QueueJobState.paused ? l.queuePausing : l.queueCancelling),
              if (job.error != null && s == QueueJobState.failed)
                Text(
                  l.queueLastError(
                    job.error == 'app.stopped' ? l.queueAppStopped : '\u2068${job.error}\u2069',
                  ),
                  style: t.textTheme.bodySmall?.copyWith(color: t.colorScheme.error),
                ),
              if (job.requestedBy != null)
                Text(
                  job.approvedBy == null
                      ? l.queueRequestedBy(job.requestedBy!)
                      : l.queueRequestedApproved(job.requestedBy!, job.approvedBy!),
                  style: t.textTheme.bodySmall,
                ),
              if (job.uncertain != null) UncertainCard(job: job),
              Wrap(
                spacing: SlsSpace.sm,
                children: [
                  if (s == QueueJobState.awaitingApproval) ...[
                    FilledButton.icon(
                      key: const Key('queue-approve'),
                      onPressed: () => decideApproval(context, ref, job, approve: true),
                      icon: const Icon(Icons.verified_rounded),
                      label: Text(l.approvalApprove),
                    ),
                    OutlinedButton(
                      key: const Key('queue-reject'),
                      onPressed: () => decideApproval(context, ref, job, approve: false),
                      child: Text(l.approvalReject),
                    ),
                  ],
                  if (s == QueueJobState.pending || s == QueueJobState.printing)
                    OutlinedButton.icon(
                      key: const Key('queue-pause'),
                      onPressed: req != null ? null : () => act((q) => q.pause(job.id)),
                      icon: const Icon(Icons.pause_rounded),
                      label: Text(l.queuePause),
                    ),
                  if (s == QueueJobState.paused && job.uncertain == null)
                    FilledButton.icon(
                      key: const Key('queue-resume'),
                      onPressed: () => act((q) => q.resume(job.id)),
                      icon: const Icon(Icons.play_arrow_rounded),
                      label: Text(l.queueResume),
                    ),
                  if (s == QueueJobState.failed && job.uncertain == null)
                    FilledButton.icon(
                      key: const Key('queue-retry'),
                      onPressed: () => act((q) => q.retry(job.id)),
                      icon: const Icon(Icons.replay_rounded),
                      label: Text(l.queueRetryFrom('${rowOf(job, job.sentUnits)}')),
                    ),
                  if (!s.finished && s != QueueJobState.awaitingApproval)
                    TextButton(
                      key: const Key('queue-cancel'),
                      onPressed: req == QueueJobState.cancelled
                          ? null
                          : () => act((q) => q.cancel(job.id)),
                      child: Text(l.queueCancel),
                    ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }

  static String _eta(AppLocalizations l, Duration d) =>
      d.inSeconds < 60 ? l.queueEtaUnderMinute : l.queueEtaMinutes('${(d.inSeconds / 60).ceil()}');
}
