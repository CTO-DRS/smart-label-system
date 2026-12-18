import 'dart:typed_data';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:sls_printing/sls_printing.dart';

import '../../../data/repositories/printer_repository.dart';
import '../../../designsystem/illustrations.dart';
import '../../../designsystem/surfaces.dart';
import '../../../designsystem/tokens.dart';
import '../../../shared/l10n/gen/app_localizations.dart';
import '../application/print_service.dart';
import '../application/printing_providers.dart';
import 'print_feedback.dart';
import 'printer_language_ui.dart';
import '../../queue/presentation/queue_badge.dart';
import '../../smart/presentation/help_button.dart';

/// Printers: one card per configured printer with its specs, state and the
/// utility actions (test label, calibrate, configuration label).
class PrintersPage extends ConsumerWidget {
  const PrintersPage({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l = AppLocalizations.of(context);
    final printers = ref.watch(printersProvider);
    final count = printers.value?.length ?? 0;
    return Scaffold(
      body: SafeArea(
        bottom: false,
        child: CustomScrollView(
          slivers: [
            SliverToBoxAdapter(
              child: PageHeader(
                title: l.printers,
                subtitle: count == 0 ? l.printersNone : l.printersCount(count),
                actions: [
                  const HelpButton(screen: 'printers'),
                  IconButton(
                    key: const Key('open-queue'),
                    tooltip: l.queueTitle,
                    onPressed: () => context.go('/printers/queue'),
                    icon: const QueueBadge(child: Icon(Icons.queue_rounded)),
                  ),
                  IconButton(
                    key: const Key('open-jobs'),
                    tooltip: l.printJobs,
                    onPressed: () => context.go('/printers/jobs'),
                    icon: const Icon(Icons.history_rounded),
                  ),
                  const SizedBox(width: SlsSpace.xs),
                  FilledButton.icon(
                    key: const Key('add-printer'),
                    onPressed: () => context.go('/printers/add'),
                    icon: const Icon(Icons.add_rounded),
                    label: Text(l.addPrinter),
                  ),
                ],
              ),
            ),
            ...printers.when(
              loading: () => [
                const SliverToBoxAdapter(child: Center(child: CircularProgressIndicator())),
              ],
              error: (e, _) => [SliverToBoxAdapter(child: Center(child: Text('$e')))],
              data: (list) => list.isEmpty
                  ? [
                      SliverToBoxAdapter(
                        child: Padding(
                          padding: const EdgeInsets.all(SlsSpace.xxl),
                          child: Column(
                            children: [
                              const EmptyIllustration(),
                              const SizedBox(height: SlsSpace.lg),
                              Text(l.noPrinters, textAlign: TextAlign.center),
                            ],
                          ),
                        ),
                      ),
                    ]
                  : [
                      SliverPadding(
                        padding: const EdgeInsets.fromLTRB(
                          SlsSpace.xl,
                          SlsSpace.sm,
                          SlsSpace.xl,
                          120,
                        ),
                        sliver: SliverList.separated(
                          itemCount: list.length,
                          separatorBuilder: (_, _) => const SizedBox(height: SlsSpace.md),
                          itemBuilder: (_, i) => _PrinterCard(setup: list[i]),
                        ),
                      ),
                    ],
            ),
          ],
        ),
      ),
    );
  }
}

class _PrinterCard extends ConsumerWidget {
  const _PrinterCard({required this.setup});
  final PrinterSetup setup;

  Future<void> _send(BuildContext context, WidgetRef ref, String action) async {
    final l = AppLocalizations.of(context);
    final service = ref.read(printServiceProvider);
    try {
      if (action == 'test_print') {
        await service.sendTestLabel(setup);
        if (context.mounted) showSnack(context, l.testLabelSent);
        return;
      }
      final Uint8List bytes = action == 'calibrate' ? epl2AutoSenseBytes() : epl2ConfigLabelBytes();
      await service.sendUtility(setup, bytes, action);
      if (action == 'calibrate') {
        await ref.read(printerRepositoryProvider).markCalibrated(setup.profile.id, DateTime.now());
      }
      if (context.mounted) showSnack(context, l.sentBytes('${bytes.length}'));
    } on Object catch (e) {
      if (context.mounted) showSnack(context, printErrorText(l, e));
    }
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l = AppLocalizations.of(context);
    final t = Theme.of(context).textTheme;
    final c = Theme.of(context).colorScheme;
    final i = setup.info, p = setup.profile;
    final epl = i.language == PrinterLanguage.epl2 || i.language == PrinterLanguage.raster;
    String mm(int hmm) => (hmm / 100).toStringAsFixed(hmm % 100 == 0 ? 0 : 1);
    return SlsCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              IconBadge(setup.isDefault ? Icons.star_rounded : Icons.print_rounded),
              const SizedBox(width: SlsSpace.md),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(i.displayName, style: t.titleMedium),
                    const SizedBox(height: SlsSpace.xxs),
                    setup.isVerified
                        ? StatusPill(label: l.printerVerified, color: SlsColors.tealDeep)
                        : StatusPill(label: l.printerUnverified, color: SlsColors.amber),
                  ],
                ),
              ),
              IconButton(
                tooltip: l.editPrinter,
                icon: const Icon(Icons.edit_outlined),
                onPressed: () => context.go('/printers/edit/${i.id}'),
              ),
            ],
          ),
          const SizedBox(height: SlsSpace.md),
          Wrap(
            spacing: SlsSpace.xs,
            runSpacing: SlsSpace.xs,
            children: [
              SpecChip(i.model, icon: Icons.memory_rounded),
              SpecChip(languageLabel(l, i.language), icon: Icons.code_rounded),
              SpecChip(i.transport.name, icon: Icons.cable_rounded),
              SpecChip('${i.dpi} dpi'),
              SpecChip('${mm(p.widthHmm)}×${mm(p.heightHmm)} ${l.mm}', icon: Icons.straighten),
            ],
          ),
          Divider(height: SlsSpace.xl, color: c.outlineVariant),
          Wrap(
            spacing: SlsSpace.sm,
            runSpacing: SlsSpace.sm,
            children: [
              if (!setup.isVerified)
                FilledButton.icon(
                  key: Key('verify-${i.id}'),
                  onPressed: () async {
                    if (await testAndAsk(context, ref, setup)) {
                      await ref.read(printerRepositoryProvider).markVerified(i.id, DateTime.now());
                    }
                  },
                  icon: const Icon(Icons.fact_check_outlined),
                  label: Text(l.testAndConfirm),
                ),
              FilledButton.tonalIcon(
                key: Key('test-print-${i.id}'),
                onPressed: () => _send(context, ref, 'test_print'),
                icon: const Icon(Icons.receipt_long_rounded),
                label: Text(l.testPrint),
              ),
              if (epl) ...[
                OutlinedButton.icon(
                  onPressed: () => _send(context, ref, 'calibrate'),
                  icon: const Icon(Icons.tune_rounded),
                  label: Text(l.calibrate),
                ),
                OutlinedButton.icon(
                  onPressed: () => _send(context, ref, 'config_label'),
                  icon: const Icon(Icons.info_outline_rounded),
                  label: Text(l.configLabel),
                ),
              ],
            ],
          ),
        ],
      ),
    );
  }
}
