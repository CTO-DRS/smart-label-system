import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../app/app_settings.dart';
import '../../../designsystem/tokens.dart';
import '../../../shared/l10n/gen/app_localizations.dart';

/// mm / inch display unit.
class UnitsSetting extends ConsumerWidget {
  const UnitsSetting({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l = AppLocalizations.of(context);
    final unit = ref.watch(appSettingsProvider.select((s) => s.unit));
    return SegmentedButton<LengthUnit>(
      key: const Key('units'),
      segments: [
        ButtonSegment(value: LengthUnit.mm, label: Text(l.unitsMm)),
        ButtonSegment(value: LengthUnit.inch, label: Text(l.unitsInch)),
      ],
      selected: {unit},
      onSelectionChanged: (s) => ref.read(appSettingsProvider.notifier).setUnit(s.first),
    );
  }
}

/// Open Food Facts lookup switch (off by default) with its privacy note.
class ScanSettings extends ConsumerWidget {
  const ScanSettings({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l = AppLocalizations.of(context);
    final on = ref.watch(appSettingsProvider.select((s) => s.offLookup));
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        SwitchListTile(
          key: const Key('off-lookup'),
          contentPadding: EdgeInsets.zero,
          value: on,
          title: Text(l.offLookup),
          onChanged: (v) => ref.read(appSettingsProvider.notifier).setOffLookup(v),
        ),
        const SizedBox(height: SlsSpace.xs),
        Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Icon(Icons.privacy_tip_outlined, size: 18, color: Theme.of(context).hintColor),
            const SizedBox(width: SlsSpace.sm),
            Expanded(
              child: Text(
                l.offPrivacy,
                key: const Key('off-privacy'),
                style: Theme.of(context).textTheme.bodySmall,
              ),
            ),
          ],
        ),
      ],
    );
  }
}
