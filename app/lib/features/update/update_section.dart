import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart' as intl;
import 'package:sls_integration/sls_integration.dart';

import '../../app/version.dart';
import '../../designsystem/tokens.dart';
import '../../shared/l10n/gen/app_localizations.dart';
import 'update_providers.dart';

/// Settings → «التحديثات»: opt-in daily check, the newest version with its
/// Arabic notes and a link to the right file. The app never installs it.
class UpdateSection extends ConsumerWidget {
  const UpdateSection({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l = AppLocalizations.of(context);
    final t = Theme.of(context).textTheme;
    final s = ref.watch(updateControllerProvider);
    final ctrl = ref.read(updateControllerProvider.notifier);
    final r = s.result;
    String ltr(String v) => '\u2066$v\u2069';
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        SwitchListTile(
          key: const Key('update-switch'),
          contentPadding: EdgeInsets.zero,
          value: s.enabled,
          title: Text(l.updateSwitch),
          subtitle: Text(l.updateSwitchNote),
          onChanged: s.loaded ? ctrl.setEnabled : null,
        ),
        Wrap(
          spacing: SlsSpace.md,
          crossAxisAlignment: WrapCrossAlignment.center,
          children: [
            Text(l.updateCurrent(ltr(appVersion)), style: t.bodyMedium),
            OutlinedButton.icon(
              key: const Key('update-check'),
              onPressed: s.loaded && !s.checking ? ctrl.check : null,
              icon: s.checking
                  ? const SizedBox.square(
                      dimension: 16,
                      child: CircularProgressIndicator(strokeWidth: 2),
                    )
                  : const Icon(Icons.refresh_rounded),
              label: Text(s.checking ? l.updateChecking : l.updateCheckNow),
            ),
          ],
        ),
        if (s.lastAttempt != null)
          Text(
            l.updateLastCheck(ltr(intl.DateFormat.yMd().add_Hm().format(s.lastAttempt!.toLocal()))),
            style: t.bodySmall,
          ),
        if (r != null && !s.checking) ...[
          const SizedBox(height: SlsSpace.sm),
          switch (r.status) {
            UpdateStatus.upToDate => Text(l.updateUpToDate, key: const Key('update-latest')),
            UpdateStatus.failed => Text(l.updateFailed, key: const Key('update-failed')),
            UpdateStatus.available => _Available(info: r.info!),
          },
        ],
      ],
    );
  }
}

class _Available extends ConsumerWidget {
  const _Available({required this.info});
  final UpdateInfo info;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l = AppLocalizations.of(context);
    final th = Theme.of(context);
    final open = ref.read(urlOpenerProvider);
    final v = '\u2066${info.version}\u2069';
    return Container(
      key: const Key('update-available'),
      padding: const EdgeInsets.all(SlsSpace.md),
      decoration: BoxDecoration(
        color: th.colorScheme.primaryContainer,
        borderRadius: BorderRadius.circular(SlsRadius.md),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Text(
            info.prerelease
                ? '${l.updateAvailable(v)} · ${l.updatePrerelease}'
                : l.updateAvailable(v),
            style: th.textTheme.titleMedium,
          ),
          if (info.notes.isNotEmpty) ...[
            const SizedBox(height: SlsSpace.sm),
            Text(l.updateNotes, style: th.textTheme.labelLarge),
            ConstrainedBox(
              constraints: const BoxConstraints(maxHeight: 180),
              child: SingleChildScrollView(
                child: SelectableText(plainNotes(info.notes), key: const Key('update-notes')),
              ),
            ),
          ],
          const SizedBox(height: SlsSpace.sm),
          if (info.assetName == null)
            Text(l.updateNoAsset)
          else if (info.assetSize != null)
            Text(
              l.updateDownloadSize('\u2066${(info.assetSize! / 1048576).toStringAsFixed(1)}\u2069'),
              style: th.textTheme.bodySmall,
            ),
          Wrap(
            spacing: SlsSpace.sm,
            runSpacing: SlsSpace.sm,
            children: [
              if (info.assetName != null)
                FilledButton.icon(
                  key: const Key('update-download'),
                  onPressed: () => open(Uri.parse(info.downloadUrl)),
                  icon: const Icon(Icons.download_rounded),
                  label: Text(l.updateDownload('\u2066${info.assetName}\u2069')),
                ),
              OutlinedButton(
                key: const Key('update-page'),
                onPressed: () => open(Uri.parse(info.pageUrl)),
                child: Text(l.updateReleasePage),
              ),
            ],
          ),
          const SizedBox(height: SlsSpace.xs),
          Text(l.updateInstallNote, style: th.textTheme.bodySmall),
        ],
      ),
    );
  }
}

/// Release notes without Markdown marks: headings lose their `#`, list
/// dashes become bullets, `**bold**` and back-ticks are dropped.
String plainNotes(String md) => md
    .split('\n')
    .map(
      (line) => line
          .replaceFirst(RegExp(r'^\s*#{1,6}\s*'), '')
          .replaceFirstMapped(RegExp(r'^(\s*)[-*]\s+'), (m) => '${m[1]}• ')
          .replaceAll('**', '')
          .replaceAll('`', ''),
    )
    .join('\n')
    .trim();
