import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../app/app_settings.dart';
import '../../../designsystem/tokens.dart';
import '../../../shared/l10n/gen/app_localizations.dart';

/// Settings > Accessibility (ADR 0019): high contrast, text size and a note
/// on screen-reader support, with a live preview line.
class A11ySettings extends ConsumerWidget {
  const A11ySettings({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l = AppLocalizations.of(context);
    final t = Theme.of(context).textTheme;
    final s = ref.watch(appSettingsProvider);
    final ctrl = ref.read(appSettingsProvider.notifier);
    String label(double v) => v == 0 ? l.a11yTextSystem : '${(v * 100).round()}%';
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        SwitchListTile(
          key: const Key('a11y-high-contrast'),
          contentPadding: EdgeInsets.zero,
          secondary: const Icon(Icons.contrast_rounded),
          title: Text(l.a11yHighContrast),
          subtitle: Text(l.a11yHighContrastHelp),
          value: s.highContrast,
          onChanged: ctrl.setHighContrast,
        ),
        const SizedBox(height: SlsSpace.sm),
        Text(l.a11yTextSize, style: t.titleSmall),
        const SizedBox(height: SlsSpace.sm),
        Wrap(
          spacing: SlsSpace.sm,
          runSpacing: SlsSpace.sm,
          children: [
            for (final v in AppSettings.textScales)
              ChoiceChip(
                key: Key('a11y-text-${(v * 100).round()}'),
                label: Text(label(v)),
                selected: s.textScale == v,
                onSelected: (_) => ctrl.setTextScale(v),
              ),
          ],
        ),
        const SizedBox(height: SlsSpace.xs),
        Text(l.a11yTextHelp, style: t.bodySmall),
        const SizedBox(height: SlsSpace.md),
        Container(
          key: const Key('a11y-preview'),
          padding: const EdgeInsets.all(SlsSpace.md),
          decoration: BoxDecoration(
            border: Border.all(color: Theme.of(context).colorScheme.outline),
            borderRadius: BorderRadius.circular(SlsRadius.md),
          ),
          child: Text(l.a11yPreview, style: t.bodyLarge),
        ),
        const SizedBox(height: SlsSpace.md),
        Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const ExcludeSemantics(child: Icon(Icons.record_voice_over_outlined, size: 20)),
            const SizedBox(width: SlsSpace.sm),
            Expanded(child: Text(l.a11yReaderHelp, style: t.bodySmall)),
          ],
        ),
      ],
    );
  }
}
