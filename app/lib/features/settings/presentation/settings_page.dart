import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../app/app_settings.dart';
import '../../../app/providers.dart';
import '../../../designsystem/components.dart';
import '../../../designsystem/tokens.dart';
import '../../../shared/l10n/gen/app_localizations.dart';
import '../application/backup_actions.dart';

class SettingsPage extends ConsumerWidget {
  const SettingsPage({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l = AppLocalizations.of(context);
    final settings = ref.watch(appSettingsProvider);
    final ctrl = ref.read(appSettingsProvider.notifier);
    final backup = BackupActions(context, ref);
    final root = ref.watch(fileStoreProvider)?.root.path;
    return Scaffold(
      appBar: AppBar(title: Text(l.settings)),
      body: ListView(
        padding: const EdgeInsets.all(SlsSpace.xl),
        children: [
          SectionHeader(l.appearance),
          SegmentedButton<ThemeMode>(
            key: const Key('theme-mode'),
            segments: [
              ButtonSegment(
                value: ThemeMode.system,
                label: Text(l.themeSystem),
                icon: const Icon(Icons.brightness_auto),
              ),
              ButtonSegment(
                value: ThemeMode.light,
                label: Text(l.themeLight),
                icon: const Icon(Icons.light_mode),
              ),
              ButtonSegment(
                value: ThemeMode.dark,
                label: Text(l.themeDark),
                icon: const Icon(Icons.dark_mode),
              ),
            ],
            selected: {settings.themeMode},
            onSelectionChanged: (s) => ctrl.setThemeMode(s.first),
          ),
          const SizedBox(height: SlsSpace.xl),
          SectionHeader(l.language),
          SegmentedButton<String>(
            key: const Key('language'),
            segments: [
              ButtonSegment(value: 'ar', label: Text(l.arabic)),
              ButtonSegment(value: 'en', label: Text(l.english)),
            ],
            selected: {settings.locale.languageCode},
            onSelectionChanged: (s) => ctrl.setLocale(Locale(s.first)),
          ),
          const SizedBox(height: SlsSpace.xl),
          SectionHeader(l.backupRestore),
          Wrap(
            spacing: SlsSpace.md,
            runSpacing: SlsSpace.md,
            children: [
              FilledButton.icon(
                onPressed: backup.export,
                icon: const Icon(Icons.backup_outlined),
                label: Text(l.exportBackup),
              ),
              OutlinedButton.icon(
                onPressed: backup.restore,
                icon: const Icon(Icons.restore),
                label: Text(l.restoreBackup),
              ),
            ],
          ),
          if (root != null) ...[
            const SizedBox(height: SlsSpace.sm),
            SelectableText(l.backupFolder(root), style: Theme.of(context).textTheme.bodySmall),
          ],
          const SizedBox(height: SlsSpace.xl),
          SectionHeader(l.about),
          Text(l.aboutBody),
        ],
      ),
    );
  }
}
