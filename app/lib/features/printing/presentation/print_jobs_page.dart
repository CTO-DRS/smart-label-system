import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:intl/intl.dart';
import 'package:sls_printing/sls_printing.dart';

import '../../../data/repositories/print_job_repository.dart';
import '../../../designsystem/components.dart';
import '../../../designsystem/tokens.dart';
import '../../../shared/l10n/gen/app_localizations.dart';
import '../application/printing_providers.dart';
import 'print_feedback.dart';
import '../../smart/presentation/help_button.dart';

/// The print log, newest first, with reprint (same revision + profile).
class PrintJobsPage extends ConsumerWidget {
  const PrintJobsPage({super.key});

  Future<void> _reprint(BuildContext context, WidgetRef ref, PrintJobView j) async {
    final l = AppLocalizations.of(context);
    final service = ref.read(printServiceProvider);
    try {
      final job = await service.prepareReprint(j);
      await service.printDesign(job);
      if (context.mounted) showSnack(context, l.sentBytes('${job.bytes.length}'));
    } on Object catch (e) {
      if (context.mounted) showSnack(context, printErrorText(l, e));
    }
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l = AppLocalizations.of(context);
    final fmt = DateFormat.yMd().add_Hm();
    return Scaffold(
      appBar: AppBar(
        title: Text(l.printJobs),
        leading: IconButton(
          tooltip: MaterialLocalizations.of(context).backButtonTooltip,
          icon: const BackButtonIcon(),
          onPressed: () => context.go('/printers'),
        ),
        actions: const [HelpButton(screen: 'printers')],
      ),
      body: ref
          .watch(printJobsProvider)
          .when(
            loading: () => const Center(child: CircularProgressIndicator()),
            error: (e, _) => EmptyState(icon: Icons.error_outline, message: '$e'),
            data: (jobs) => jobs.isEmpty
                ? EmptyState(icon: Icons.history, message: l.noJobs)
                : ListView.separated(
                    padding: const EdgeInsets.all(SlsSpace.lg),
                    itemCount: jobs.length,
                    separatorBuilder: (_, _) => const Divider(height: 1),
                    itemBuilder: (_, i) {
                      final j = jobs[i];
                      final status = switch (j.status) {
                        PrintStatus.done => l.statusDone,
                        PrintStatus.failed => l.statusFailed,
                        _ => l.statusSending,
                      };
                      return ListTile(
                        leading: Icon(
                          j.status == PrintStatus.failed ? Icons.error_outline : Icons.check_circle,
                          color: j.status == PrintStatus.failed
                              ? Theme.of(context).colorScheme.error
                              : null,
                        ),
                        title: Text('${j.designName} ×${j.copies}'),
                        subtitle: Text(
                          [
                            fmt.format(j.createdAt),
                            status,
                            if (j.path != null) j.path!,
                            if (j.error != null) j.error!,
                          ].join(' · '),
                        ),
                        trailing: TextButton(
                          onPressed: () => _reprint(context, ref, j),
                          child: Text(l.reprint),
                        ),
                      );
                    },
                  ),
          ),
    );
  }
}
