import 'dart:typed_data';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:sls_printing/sls_printing.dart';

import '../../../data/repositories/printer_repository.dart';
import '../../../designsystem/components.dart';
import '../../../designsystem/tokens.dart';
import '../../../shared/l10n/gen/app_localizations.dart';
import '../application/print_service.dart';
import '../application/printing_providers.dart';
import '../application/test_label.dart';
import 'print_feedback.dart';

class PrintersPage extends ConsumerWidget {
  const PrintersPage({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l = AppLocalizations.of(context);
    final printers = ref.watch(printersProvider);
    return Scaffold(
      appBar: AppBar(
        title: Text(l.printers),
        actions: [
          TextButton.icon(
            key: const Key('open-jobs'),
            onPressed: () => context.go('/printers/jobs'),
            icon: const Icon(Icons.history),
            label: Text(l.printJobs),
          ),
        ],
      ),
      floatingActionButton: FloatingActionButton.extended(
        key: const Key('add-printer'),
        onPressed: () => context.go('/printers/edit/new'),
        icon: const Icon(Icons.add),
        label: Text(l.addPrinter),
      ),
      body: printers.when(
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (e, _) => EmptyState(icon: Icons.error_outline, message: '$e'),
        data: (list) => list.isEmpty
            ? EmptyState(icon: Icons.print_outlined, message: l.noPrinters)
            : ListView(
                padding: const EdgeInsets.all(SlsSpace.lg),
                children: [for (final s in list) _PrinterCard(setup: s)],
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
      final Uint8List bytes;
      if (action == 'test_print') {
        final doc = buildTestLabel(setup.profile, setup.info);
        bytes = (await service.prepare(doc, setup)).bytes;
      } else {
        bytes = action == 'calibrate' ? epl2AutoSenseBytes() : epl2ConfigLabelBytes();
      }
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
    final i = setup.info, p = setup.profile;
    final epl = i.language != PrinterLanguage.zpl;
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(SlsSpace.md),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            ListTile(
              contentPadding: EdgeInsets.zero,
              leading: Icon(setup.isDefault ? Icons.star : Icons.print_outlined),
              title: Text(i.displayName),
              subtitle: Text(
                '${i.model} · ${i.language.name.toUpperCase()} · ${i.transport.name} · '
                '${p.widthHmm / 100}×${p.heightHmm / 100} mm',
              ),
              trailing: IconButton(
                tooltip: l.editPrinter,
                icon: const Icon(Icons.edit_outlined),
                onPressed: () => context.go('/printers/edit/${i.id}'),
              ),
            ),
            Wrap(
              spacing: SlsSpace.sm,
              runSpacing: SlsSpace.sm,
              children: [
                FilledButton.tonalIcon(
                  key: Key('test-print-${i.id}'),
                  onPressed: () => _send(context, ref, 'test_print'),
                  icon: const Icon(Icons.straighten),
                  label: Text(l.testPrint),
                ),
                if (epl) ...[
                  OutlinedButton(
                    onPressed: () => _send(context, ref, 'calibrate'),
                    child: Text(l.calibrate),
                  ),
                  OutlinedButton(
                    onPressed: () => _send(context, ref, 'config_label'),
                    child: Text(l.configLabel),
                  ),
                ],
              ],
            ),
          ],
        ),
      ),
    );
  }
}
