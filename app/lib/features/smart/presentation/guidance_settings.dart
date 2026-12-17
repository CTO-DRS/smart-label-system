import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../designsystem/tokens.dart';
import '../../../shared/l10n/gen/app_localizations.dart';
import '../application/smart_providers.dart';

/// Settings: beginner/expert mode and «إعادة ضبط التلميحات».
class GuidanceSettings extends ConsumerWidget {
  const GuidanceSettings({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l = AppLocalizations.of(context);
    final memory = ref.watch(guidanceMemoryProvider).value;
    final ctrl = ref.read(guidanceMemoryProvider.notifier);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        SegmentedButton<bool>(
          key: const Key('guidance-mode'),
          segments: [
            ButtonSegment(
              value: false,
              label: Text(l.modeBeginner),
              icon: const Icon(Icons.school_outlined),
            ),
            ButtonSegment(
              value: true,
              label: Text(l.modeExpert),
              icon: const Icon(Icons.bolt_rounded),
            ),
          ],
          selected: {memory?.expert ?? false},
          onSelectionChanged: memory == null ? null : (s) => ctrl.setExpert(s.first),
        ),
        const SizedBox(height: SlsSpace.sm),
        Text(l.modeHint, style: Theme.of(context).textTheme.bodySmall),
        const SizedBox(height: SlsSpace.md),
        Align(
          alignment: AlignmentDirectional.centerStart,
          child: OutlinedButton.icon(
            key: const Key('reset-tips'),
            onPressed: () async {
              await ctrl.resetTips();
              if (!context.mounted) return;
              ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(l.tipsResetDone)));
            },
            icon: const Icon(Icons.restart_alt_rounded),
            label: Text(l.resetTips),
          ),
        ),
      ],
    );
  }
}
