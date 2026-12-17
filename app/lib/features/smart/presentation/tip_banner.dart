import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:sls_assistant/sls_assistant.dart';

import '../../../designsystem/tokens.dart';
import '../../../shared/l10n/gen/app_localizations.dart';
import '../application/smart_providers.dart';

/// Inline tips for one screen, from the guidance rules. Never blocks:
/// each tip can be dismissed and expert mode hides the teaching ones.
/// [onFix] handles `fix` actions (`barcode`, `shrink`, `saveTemplate`, …);
/// `route` actions navigate.
class TipBanner extends ConsumerWidget {
  const TipBanner({super.key, required this.facts, required this.screen, this.onFix, this.max = 2});
  final Map<String, Object?> facts;
  final String screen;
  final void Function(String arg)? onFix;
  final int max;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final engine = ref.watch(guidanceEngineProvider).value;
    final memory = ref.watch(guidanceMemoryProvider).value;
    if (engine == null || memory == null) return const SizedBox.shrink();
    final tips = engine.evaluate({...facts, Facts.screen: screen}, memory, screen: screen);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        for (final tip in tips.take(max))
          Padding(
            padding: const EdgeInsets.only(top: SlsSpace.sm),
            child: TipTile(tip: tip, onFix: onFix),
          ),
      ],
    );
  }
}

class TipTile extends ConsumerWidget {
  const TipTile({super.key, required this.tip, this.onFix, this.leading});
  final GuidanceTip tip;
  final void Function(String arg)? onFix;
  final Widget? leading;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l = AppLocalizations.of(context);
    final lang = Localizations.localeOf(context).languageCode;
    final c = Theme.of(context).colorScheme;
    final t = Theme.of(context).textTheme;
    final warn = tip.rule.isWarning;
    final a = tip.rule.action;
    final canAct = a != null && (a.kind != 'fix' || onFix != null);
    return Material(
      key: Key('tip-${tip.id}'),
      color: warn ? c.errorContainer : c.secondaryContainer,
      borderRadius: BorderRadius.circular(SlsRadius.md),
      child: Padding(
        padding: const EdgeInsets.fromLTRB(SlsSpace.md, SlsSpace.sm, SlsSpace.xs, SlsSpace.sm),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Padding(
              padding: const EdgeInsets.only(top: 2),
              child:
                  leading ??
                  Icon(
                    warn ? Icons.warning_amber_rounded : Icons.lightbulb_outline_rounded,
                    color: warn ? c.onErrorContainer : c.onSecondaryContainer,
                  ),
            ),
            const SizedBox(width: SlsSpace.sm),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(tip.title.of(lang), style: t.titleSmall),
                  Text(tip.body.of(lang), style: t.bodySmall),
                  if (canAct)
                    Padding(
                      padding: const EdgeInsets.only(top: SlsSpace.xs),
                      child: FilledButton.tonal(
                        key: Key('tip-act-${tip.id}'),
                        onPressed: () => runTipAction(context, ref, a, onFix),
                        child: Text(a.label.of(lang)),
                      ),
                    ),
                ],
              ),
            ),
            if (tip.rule.dismissible)
              IconButton(
                key: Key('tip-dismiss-${tip.id}'),
                tooltip: l.dismissTip,
                visualDensity: VisualDensity.compact,
                icon: const Icon(Icons.close_rounded, size: 18),
                onPressed: () => ref.read(guidanceMemoryProvider.notifier).dismiss(tip.id),
              ),
          ],
        ),
      ),
    );
  }
}

/// Runs a tip's action: routes navigate, fixes go to [onFix].
void runTipAction(
  BuildContext context,
  WidgetRef ref,
  GuidanceAction a,
  void Function(String arg)? onFix,
) {
  switch (a.kind) {
    case 'route':
      context.go(a.arg ?? '/');
    case _:
      onFix?.call(a.arg ?? a.kind);
  }
}
