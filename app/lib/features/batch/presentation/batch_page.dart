import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:sls_printing/sls_printing.dart';

import '../../../designsystem/brand.dart';
import '../../../designsystem/label_preview.dart';
import '../../../designsystem/tokens.dart';
import '../../../shared/l10n/gen/app_localizations.dart';
import '../../printing/presentation/print_feedback.dart';
import '../application/batch_controller.dart';
import '../application/batch_print_service.dart';
import '../../printing/application/required_check.dart';
import 'batch_queue_action.dart';
import 'batch_settings.dart';
import '../../smart/application/smart_providers.dart';
import '../../smart/presentation/help_button.dart';
import '../../team/presentation/approval_dialog.dart';

/// "N records × copies" with a record navigator over the exact merged
/// labels, per-record checks, and printing in jobs after confirmation.
class BatchPage extends ConsumerStatefulWidget {
  const BatchPage({super.key, required this.designId, this.sourceId});
  final String designId;
  final String? sourceId;

  @override
  ConsumerState<BatchPage> createState() => _BatchPageState();
}

class _BatchPageState extends ConsumerState<BatchPage> {
  String? _progress;
  bool _busy = false;

  @override
  void initState() {
    super.initState();
    final src = widget.sourceId;
    if (src != null) {
      WidgetsBinding.instance.addPostFrameCallback((_) async {
        // Wait for the design to load before mapping the source.
        for (
          var i = 0;
          i < 50 && ref.read(batchControllerProvider(widget.designId)).template == null;
          i++
        ) {
          await Future<void>.delayed(const Duration(milliseconds: 20));
        }
        if (mounted) {
          await ref.read(batchControllerProvider(widget.designId).notifier).selectSource(src);
        }
      });
    }
  }

  Future<void> _print() async {
    final l = AppLocalizations.of(context);
    final s = ref.read(batchControllerProvider(widget.designId));
    final plan = s.plan;
    if (plan == null || s.printer == null || s.template == null) return;
    if (s.rows.isNotEmpty && !await ensureRecordsFilled(context, s.template!, s.records)) return;
    if (!mounted) return;
    ref.read(guidanceMemoryProvider.notifier).master('batch');
    final ok = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: Text(l.batchPrint),
        content: Text(
          '${l.batchSummary(plan.count(RecordStatus.ok), plan.totalLabels)}\n${l.previewBeforePrint}',
        ),
        actions: [
          TextButton(onPressed: () => Navigator.pop(ctx, false), child: Text(l.cancel)),
          FilledButton(
            key: const Key('batch-confirm'),
            onPressed: () => Navigator.pop(ctx, true),
            child: Text(l.printLabels(plan.totalLabels)),
          ),
        ],
      ),
    );
    if (ok != true || !mounted) return;
    final approved = await ensureApproved(
      context,
      ref,
      labels: plan.totalLabels,
      designId: widget.designId,
      title: s.template!.name,
    );
    if (!approved || !mounted) return;
    setState(() => _busy = true);
    try {
      final sent = await ref
          .read(batchPrintServiceProvider)
          .run(
            template: s.template!,
            plan: plan,
            setup: s.printer!,
            sourceId: s.sourceId,
            recordIds: s.recordIds.isEmpty ? null : s.recordIds,
            onProgress: (n, total, _) => setState(() => _progress = l.jobsProgress(n, total)),
          );
      if (mounted) showSnack(context, l.batchDone(sent));
    } on Object catch (e) {
      if (mounted) showSnack(context, printErrorText(l, e));
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    final s = ref.watch(batchControllerProvider(widget.designId));
    final wide = MediaQuery.sizeOf(context).width >= SlsBreakpoints.wide;
    final settings = BatchSettings(designId: widget.designId);
    final preview = _Preview(designId: widget.designId);
    final plan = s.plan;
    final canPrint = !_busy && plan != null && plan.labels.isNotEmpty && s.printer != null;
    return Scaffold(
      appBar: AppBar(
        leading: IconButton(
          tooltip: MaterialLocalizations.of(context).backButtonTooltip,
          icon: const BackButtonIcon(),
          onPressed: () => context.canPop() ? context.pop() : context.go('/'),
        ),
        title: Text('${l.batchPrint} · ${s.template?.name ?? ''}'),
        actions: const [HelpButton(screen: 'batch')],
      ),
      bottomNavigationBar: SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(SlsSpace.md),
          child: Row(
            children: [
              Expanded(
                child: Text(
                  _progress ??
                      (plan == null
                          ? ''
                          : l.batchSummary(plan.count(RecordStatus.ok), plan.totalLabels)),
                  key: const Key('batch-summary'),
                  style: Theme.of(context).textTheme.titleSmall,
                ),
              ),
              IconButton(
                key: const Key('batch-queue'),
                tooltip: l.queueSend,
                onPressed: !_busy && s.template != null && s.printer != null
                    ? () => sendBatchToQueue(context, ref, s)
                    : null,
                icon: const Icon(Icons.queue_rounded),
              ),
              const SizedBox(width: SlsSpace.xs),
              FilledButton.icon(
                key: const Key('batch-print'),
                onPressed: canPrint ? _print : null,
                icon: _busy
                    ? const SizedBox.square(
                        dimension: 18,
                        child: CircularProgressIndicator(strokeWidth: 2),
                      )
                    : const Icon(Icons.print_rounded),
                label: Text(l.printLabels(plan?.totalLabels ?? 0)),
              ),
            ],
          ),
        ),
      ),
      body: s.template == null
          ? const Center(child: CircularProgressIndicator())
          : wide
          ? Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                SizedBox(
                  width: 380,
                  child: ListView(padding: const EdgeInsets.all(SlsSpace.xl), children: [settings]),
                ),
                const VerticalDivider(width: 1),
                Expanded(
                  child: ListView(padding: const EdgeInsets.all(SlsSpace.xl), children: [preview]),
                ),
              ],
            )
          : ListView(
              padding: const EdgeInsets.all(SlsSpace.lg),
              children: [
                preview,
                const SizedBox(height: SlsSpace.xl),
                settings,
              ],
            ),
    );
  }
}

class _Preview extends ConsumerWidget {
  const _Preview({required this.designId});
  final String designId;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l = AppLocalizations.of(context);
    final c = Theme.of(context).colorScheme;
    final s = ref.watch(batchControllerProvider(designId));
    final ctrl = ref.read(batchControllerProvider(designId).notifier);
    final plan = s.plan;
    if (s.error != null) return Text(l.operationFailed(s.error!), style: TextStyle(color: c.error));
    if (plan == null || plan.records.isEmpty) return const Skeleton(height: 200);
    final r = plan.records[s.current];
    final doc = r.merged ?? s.template!;
    final (color, label) = switch (r.status) {
      RecordStatus.ok => (c.primary, l.statusOk),
      RecordStatus.invalid => (c.error, l.statusInvalid),
      RecordStatus.skipped => (c.outline, l.statusSkipped),
      RecordStatus.blocked => (c.error, l.statusBlocked),
    };
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Wrap(
          spacing: SlsSpace.sm,
          runSpacing: SlsSpace.sm,
          children: [
            for (final st in RecordStatus.values)
              if (plan.count(st) > 0)
                Chip(
                  label: Text(
                    '${switch (st) {
                      RecordStatus.ok => l.statusOk,
                      RecordStatus.invalid => l.statusInvalid,
                      RecordStatus.skipped => l.statusSkipped,
                      RecordStatus.blocked => l.statusBlocked,
                    }}: ${plan.count(st)}',
                  ),
                ),
          ],
        ),
        const SizedBox(height: SlsSpace.md),
        Container(
          height: 260,
          padding: const EdgeInsets.all(SlsSpace.lg),
          decoration: BoxDecoration(
            color: c.surfaceContainerHigh,
            borderRadius: BorderRadius.circular(SlsRadius.lg),
          ),
          child: LabelPreview(key: const Key('batch-preview'), document: doc),
        ),
        const SizedBox(height: SlsSpace.sm),
        Row(
          children: [
            IconButton(
              key: const Key('batch-prev'),
              tooltip: l.prevRecord,
              icon: const Icon(Icons.chevron_left_rounded),
              onPressed: s.current > 0 ? () => ctrl.go(s.current - 1) : null,
            ),
            Expanded(
              child: Column(
                children: [
                  Text(
                    l.recordOf(r.recordIndex + 1, s.rows.isEmpty ? 1 : s.rows.length),
                    key: const Key('batch-record'),
                  ),
                  Text(
                    '$label · ${l.copies}: ${r.copies}${r.path == null ? '' : ' · ${r.path!.name}'}',
                    style: TextStyle(color: color),
                  ),
                ],
              ),
            ),
            IconButton(
              key: const Key('batch-next'),
              tooltip: l.nextRecord,
              icon: const Icon(Icons.chevron_right_rounded),
              onPressed: s.current < plan.records.length - 1 ? () => ctrl.go(s.current + 1) : null,
            ),
          ],
        ),
        for (final i in r.issues)
          Text(
            '• ${i.code}${i.detail == null ? '' : ': ${i.detail}'}',
            style: TextStyle(color: c.error),
          ),
        if (r.error != null) Text('• ${r.error}', style: TextStyle(color: c.error)),
      ],
    );
  }
}
