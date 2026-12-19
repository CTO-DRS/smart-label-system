import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../crash/crash_reports_page.dart';
import '../../update/update_section.dart';
import '../../lan/application/lan_providers.dart';
import '../../lan/presentation/lan_host_section.dart';
import '../../../app/app_settings.dart';
import '../../../app/providers.dart';
import '../../../designsystem/brand.dart';
import '../../../designsystem/surfaces.dart';
import '../../../designsystem/tokens.dart';
import '../../../shared/l10n/gen/app_localizations.dart';
import '../application/backup_actions.dart';
import 'a11y_settings.dart';
import 'input_settings.dart';
import '../../smart/presentation/guidance_settings.dart';
import '../../smart/presentation/help_button.dart';

/// Appearance, language, backup and about — one card per group.
class SettingsPage extends ConsumerWidget {
  const SettingsPage({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l = AppLocalizations.of(context);
    final t = Theme.of(context).textTheme;
    final settings = ref.watch(appSettingsProvider);
    final ctrl = ref.read(appSettingsProvider.notifier);
    final backup = BackupActions(context, ref);
    final root = ref.watch(fileStoreProvider)?.root.path;
    Widget group(IconData icon, String title, List<Widget> body) => Padding(
      padding: const EdgeInsets.only(bottom: SlsSpace.lg),
      child: SlsCard(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Row(
              children: [
                IconBadge(icon, size: 36),
                const SizedBox(width: SlsSpace.md),
                Flexible(child: Text(title, style: t.titleMedium)),
              ],
            ),
            const SizedBox(height: SlsSpace.lg),
            ...body,
          ],
        ),
      ),
    );
    return Scaffold(
      body: SafeArea(
        bottom: false,
        child: ListView(
          padding: const EdgeInsets.only(bottom: 120),
          children: [
            PageHeader(
              title: l.settings,
              actions: const [HelpButton(screen: 'settings')],
            ),
            Center(
              child: ConstrainedBox(
                constraints: const BoxConstraints(maxWidth: 720),
                child: Padding(
                  padding: const EdgeInsets.symmetric(horizontal: SlsSpace.xl),
                  child: Column(
                    children: [
                      group(Icons.palette_outlined, l.appearance, [
                        SegmentedButton<ThemeMode>(
                          key: const Key('theme-mode'),
                          segments: [
                            ButtonSegment(
                              value: ThemeMode.system,
                              label: Text(l.themeSystem),
                              icon: const Icon(Icons.brightness_auto_rounded),
                            ),
                            ButtonSegment(
                              value: ThemeMode.light,
                              label: Text(l.themeLight),
                              icon: const Icon(Icons.light_mode_rounded),
                            ),
                            ButtonSegment(
                              value: ThemeMode.dark,
                              label: Text(l.themeDark),
                              icon: const Icon(Icons.dark_mode_rounded),
                            ),
                          ],
                          selected: {settings.themeMode},
                          onSelectionChanged: (s) => ctrl.setThemeMode(s.first),
                        ),
                      ]),
                      group(Icons.accessibility_new_rounded, l.a11ySection, [const A11ySettings()]),
                      group(Icons.translate_rounded, l.language, [
                        SegmentedButton<String>(
                          key: const Key('language'),
                          segments: [
                            ButtonSegment(value: 'ar', label: Text(l.arabic)),
                            ButtonSegment(value: 'en', label: Text(l.english)),
                          ],
                          selected: {settings.locale.languageCode},
                          onSelectionChanged: (s) => ctrl.setLocale(Locale(s.first)),
                        ),
                      ]),
                      group(Icons.straighten_rounded, l.units, [const UnitsSetting()]),
                      group(Icons.qr_code_scanner_rounded, l.scanSection, [const ScanSettings()]),
                      group(Icons.school_outlined, l.guidanceSection, [const GuidanceSettings()]),
                      group(Icons.groups_2_outlined, l.teamSettingsSection, [
                        Text(l.teamSettingsHelp, style: t.bodySmall),
                        const SizedBox(height: SlsSpace.sm),
                        Wrap(
                          spacing: SlsSpace.md,
                          runSpacing: SlsSpace.md,
                          children: [
                            OutlinedButton.icon(
                              key: const Key('settings-users'),
                              onPressed: () => context.go('/team/users'),
                              icon: const Icon(Icons.manage_accounts_outlined),
                              label: Text(l.teamUsersTitle),
                            ),
                            OutlinedButton.icon(
                              key: const Key('settings-audit'),
                              onPressed: () => context.go('/team/audit'),
                              icon: const Icon(Icons.receipt_long_outlined),
                              label: Text(l.auditTitle),
                            ),
                            OutlinedButton.icon(
                              key: const Key('settings-sync'),
                              onPressed: () => context.go('/settings/sync'),
                              icon: const Icon(Icons.sync_rounded),
                              label: Text(l.syncTitle),
                            ),
                          ],
                        ),
                      ]),
                      if (ref.watch(lanHostSupportedProvider))
                        group(Icons.lan_outlined, l.lanHostSection, [const LanHostSection()]),
                      group(Icons.backup_outlined, l.backupRestore, [
                        Wrap(
                          spacing: SlsSpace.md,
                          runSpacing: SlsSpace.md,
                          children: [
                            FilledButton.icon(
                              onPressed: backup.export,
                              icon: const Icon(Icons.cloud_upload_outlined),
                              label: Text(l.exportBackup),
                            ),
                            OutlinedButton.icon(
                              onPressed: backup.restore,
                              icon: const Icon(Icons.restore_rounded),
                              label: Text(l.restoreBackup),
                            ),
                          ],
                        ),
                        if (root != null) ...[
                          const SizedBox(height: SlsSpace.sm),
                          SelectableText(l.backupFolder(root), style: t.bodySmall),
                        ],
                      ]),
                      group(Icons.monitor_heart_outlined, l.diagnosticsSection, [
                        const CrashSettings(),
                      ]),
                      group(Icons.system_update_alt_rounded, l.updateSection, [
                        const UpdateSection(),
                      ]),
                      group(Icons.info_outline_rounded, l.about, [
                        Row(
                          children: [
                            const BrandMark(size: 40),
                            const SizedBox(width: SlsSpace.md),
                            Expanded(child: Text(l.aboutBody, style: t.bodyMedium)),
                          ],
                        ),
                      ]),
                    ],
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
