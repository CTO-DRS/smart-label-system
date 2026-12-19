import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:intl/intl.dart' as intl;

import '../../app/providers.dart';
import '../../designsystem/components.dart';
import '../../designsystem/tokens.dart';
import '../../shared/crash/crash_reporter.dart';
import '../../shared/crash/crash_store.dart';
import '../../shared/errors/friendly_error.dart';
import '../../shared/files/file_access.dart';
import '../../shared/l10n/gen/app_localizations.dart';

/// Local crash reports (ADR 0019): read-only list; a report leaves the
/// device only when the user saves it to a file or copies it.
class CrashReportsPage extends ConsumerWidget {
  const CrashReportsPage({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l = AppLocalizations.of(context);
    final t = Theme.of(context).textTheme;
    final reports = ref.watch(crashReportsProvider);
    final fmt = intl.DateFormat('yyyy-MM-dd HH:mm', 'en');
    return Scaffold(
      appBar: AppBar(
        title: Text(l.crashTitle),
        leading: IconButton(
          tooltip: MaterialLocalizations.of(context).backButtonTooltip,
          icon: const BackButtonIcon(),
          onPressed: () => context.go('/settings'),
        ),
        actions: [
          if (reports.isNotEmpty)
            IconButton(
              key: const Key('crash-clear'),
              tooltip: l.crashClear,
              icon: const Icon(Icons.delete_sweep_outlined),
              onPressed: () async {
                final ok = await showDialog<bool>(
                  context: context,
                  builder: (c) => AlertDialog(
                    content: Text(l.crashClearConfirm),
                    actions: [
                      TextButton(onPressed: () => Navigator.pop(c, false), child: Text(l.cancel)),
                      FilledButton(
                        onPressed: () => Navigator.pop(c, true),
                        child: Text(l.crashClear),
                      ),
                    ],
                  ),
                );
                if (ok != true) return;
                ref.read(crashReporterProvider).store.clear();
                ref.invalidate(crashReportsProvider);
              },
            ),
        ],
      ),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(SlsSpace.lg, SlsSpace.lg, SlsSpace.lg, 120),
        children: [
          Text(l.crashIntro, style: t.bodyMedium),
          const SizedBox(height: SlsSpace.lg),
          if (reports.isEmpty)
            EmptyState(icon: Icons.verified_outlined, message: l.crashNone)
          else
            for (final (i, r) in reports.indexed)
              Card(
                key: Key('crash-$i'),
                child: ExpansionTile(
                  leading: const Icon(Icons.bug_report_outlined),
                  title: Text(r.type, maxLines: 2, overflow: TextOverflow.ellipsis),
                  subtitle: Text(
                    '${fmt.format(r.at.toLocal())} · ${r.source} · ${r.appVersion}',
                    textDirection: TextDirection.ltr,
                  ),
                  childrenPadding: const EdgeInsets.all(SlsSpace.md),
                  children: [
                    Container(
                      width: double.infinity,
                      constraints: const BoxConstraints(maxHeight: 280),
                      padding: const EdgeInsets.all(SlsSpace.sm),
                      color: Theme.of(context).colorScheme.surfaceContainerHigh,
                      child: SingleChildScrollView(
                        child: SelectableText(
                          r.toText(),
                          textDirection: TextDirection.ltr,
                          style: t.bodySmall?.copyWith(fontFamily: 'monospace'),
                        ),
                      ),
                    ),
                    const SizedBox(height: SlsSpace.sm),
                    Wrap(
                      spacing: SlsSpace.md,
                      runSpacing: SlsSpace.sm,
                      children: [
                        FilledButton.icon(
                          key: Key('crash-save-$i'),
                          onPressed: () => _save(context, ref, r),
                          icon: const Icon(Icons.save_alt_rounded),
                          label: Text(l.crashSave),
                        ),
                        OutlinedButton.icon(
                          key: Key('crash-copy-$i'),
                          onPressed: () async {
                            await Clipboard.setData(ClipboardData(text: r.toText()));
                            if (context.mounted) _toast(context, l.crashCopied);
                          },
                          icon: const Icon(Icons.copy_rounded),
                          label: Text(l.crashCopy),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
        ],
      ),
    );
  }

  static void _toast(BuildContext c, String m) =>
      ScaffoldMessenger.of(c).showSnackBar(SnackBar(content: Text(m)));

  Future<void> _save(BuildContext context, WidgetRef ref, CrashReport r) async {
    final l = AppLocalizations.of(context);
    try {
      final stamp = intl.DateFormat('yyyyMMdd-HHmmss', 'en').format(r.at);
      final saved = await ref
          .read(fileAccessProvider)
          .save(
            suggestedName: 'sls-crash-$stamp.txt',
            label: l.crashTitle,
            extensions: const ['txt'],
            bytes: Uint8List.fromList(utf8.encode(r.toText())),
            folder: 'crash_reports',
          );
      if (saved != null && context.mounted) _toast(context, l.exportedTo(saved.path));
    } on Object catch (e) {
      if (context.mounted) _toast(context, friendlyError(l, e));
    }
  }
}

/// Settings rows: opt-out switch and a link to the reports.
class CrashSettings extends ConsumerStatefulWidget {
  const CrashSettings({super.key});
  @override
  ConsumerState<CrashSettings> createState() => _CrashSettingsState();
}

class _CrashSettingsState extends ConsumerState<CrashSettings> {
  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    final reporter = ref.watch(crashReporterProvider);
    final count = ref.watch(crashReportsProvider).length;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        SwitchListTile(
          key: const Key('crash-enabled'),
          contentPadding: EdgeInsets.zero,
          title: Text(l.crashEnabled),
          subtitle: Text(l.crashEnabledHelp),
          value: reporter.enabled,
          onChanged: (v) async {
            setState(() => reporter.enabled = v);
            await ref.read(settingsRepositoryProvider).write(CrashReporter.settingsKey, v);
          },
        ),
        Align(
          alignment: AlignmentDirectional.centerStart,
          child: OutlinedButton.icon(
            key: const Key('settings-crashes'),
            onPressed: () => context.go('/settings/crashes'),
            icon: const Icon(Icons.bug_report_outlined),
            label: Text(l.crashOpen('$count')),
          ),
        ),
      ],
    );
  }
}
