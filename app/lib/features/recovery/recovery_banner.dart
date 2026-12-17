import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:intl/intl.dart';

import '../../app/router.dart';
import '../../designsystem/surfaces.dart';
import '../../designsystem/tokens.dart';
import '../../shared/l10n/gen/app_localizations.dart';
import 'recovery_journal.dart';

/// «استعادة آخر تعديل غير محفوظ؟» on Home after the app closed with an
/// edit that autosave had not stored yet. Inline, never blocking.
class RecoveryBanner extends ConsumerWidget {
  const RecoveryBanner({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final e = ref.watch(pendingRecoveryProvider).value;
    if (e == null) return const SizedBox.shrink();
    final l = AppLocalizations.of(context);
    final t = Theme.of(context).textTheme;
    final c = Theme.of(context).colorScheme;
    final time = DateFormat.yMMMd(
      Localizations.localeOf(context).toLanguageTag(),
    ).add_jm().format(e.at);
    final journal = ref.read(recoveryJournalProvider);
    return Padding(
      padding: const EdgeInsets.only(top: SlsSpace.lg),
      child: SlsCard(
        key: const Key('recovery-banner'),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Row(
              children: [
                Icon(Icons.history_rounded, color: c.primary),
                const SizedBox(width: SlsSpace.sm),
                Expanded(child: Text(l.recoveryTitle, style: t.titleMedium)),
              ],
            ),
            const SizedBox(height: SlsSpace.sm),
            Text(l.recoveryBody(e.document.name, time), style: t.bodyMedium),
            const SizedBox(height: SlsSpace.md),
            Wrap(
              spacing: SlsSpace.sm,
              runSpacing: SlsSpace.sm,
              alignment: WrapAlignment.end,
              children: [
                TextButton(
                  key: const Key('recovery-discard'),
                  onPressed: () async {
                    await journal.clear();
                    ref.invalidate(pendingRecoveryProvider);
                  },
                  child: Text(l.recoveryDiscard),
                ),
                FilledButton.icon(
                  key: const Key('recovery-restore'),
                  icon: const Icon(Icons.restore_rounded),
                  label: Text(l.recoveryRestore),
                  onPressed: () async {
                    final messenger = ScaffoldMessenger.of(context);
                    final id = await journal.restore(e);
                    ref.invalidate(pendingRecoveryProvider);
                    messenger.showSnackBar(SnackBar(content: Text(l.recoveryDone)));
                    if (context.mounted) context.go(Routes.editor(id));
                  },
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}
