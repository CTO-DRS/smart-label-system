import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:sls_assistant/sls_assistant.dart';

import '../../../app/router.dart';
import '../../../designsystem/surfaces.dart';
import '../../../designsystem/tokens.dart';
import '../../../shared/l10n/gen/app_localizations.dart';
import '../../designs/design_service.dart';
import '../../home/application/home_providers.dart';
import '../application/smart_providers.dart';
import 'tip_banner.dart';

/// Home guidance: the inline first-run tour, the «الخطوة التالية» card and
/// the «أول ملصق في 3 خطوات» checklist. All inline; nothing blocks.
class HomeGuide extends ConsumerWidget {
  const HomeGuide({super.key});

  Future<void> _fix(BuildContext context, WidgetRef ref, String arg) async {
    final recent = ref.read(recentDesignsProvider).value ?? const [];
    final last = recent.firstOrNull;
    if (last == null) return;
    if (arg == 'saveTemplate' && last.document != null) {
      await ref.read(designServiceProvider).saveAsTemplate(last.document!);
      await ref.read(guidanceMemoryProvider.notifier).master('template');
      if (!context.mounted) return;
      final l = AppLocalizations.of(context);
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(l.templateSaved)));
      return;
    }
    if (context.mounted) context.go(Routes.editor(last.id));
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final facts = ref.watch(homeFactsProvider);
    final engine = ref.watch(guidanceEngineProvider).value;
    final memory = ref.watch(guidanceMemoryProvider).value;
    if (facts == null || engine == null || memory == null) return const SizedBox.shrink();
    final l = AppLocalizations.of(context);
    final next = engine.next(facts, memory);
    final list = FirstLabelChecklist.fromFacts(facts);
    final showList = !list.complete && !memory.isDismissed('checklist') && !memory.expert;
    final children = <Widget>[
      if (!memory.tourSeen) _Tour(pages: engine.tour),
      if (next != null)
        Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Text(l.nextStepTitle, style: Theme.of(context).textTheme.titleMedium),
            const SizedBox(height: SlsSpace.xs),
            TipTile(
              key: const Key('guide-next'),
              tip: next,
              leading: const Icon(Icons.flag_rounded),
              onFix: (a) => _fix(context, ref, a),
            ),
          ],
        ),
      if (showList) _Checklist(list: list, onLatest: () => _fix(context, ref, 'latest')),
    ];
    if (children.isEmpty) return const SizedBox.shrink();
    return Column(
      key: const Key('home-guide'),
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        for (final (i, c) in children.indexed)
          Padding(
            padding: EdgeInsets.only(top: i == 0 ? 0 : SlsSpace.sm),
            child: c,
          ),
      ],
    );
  }
}

class _Tour extends ConsumerStatefulWidget {
  const _Tour({required this.pages});
  final List<LocalText> pages;
  @override
  ConsumerState<_Tour> createState() => _TourState();
}

class _TourState extends ConsumerState<_Tour> {
  int _i = 0;
  @override
  Widget build(BuildContext context) {
    if (widget.pages.isEmpty) return const SizedBox.shrink();
    final l = AppLocalizations.of(context);
    final lang = Localizations.localeOf(context).languageCode;
    final last = _i >= widget.pages.length - 1;
    void done() => ref.read(guidanceMemoryProvider.notifier).tourSeen();
    final counter = Text('${_i + 1}/${widget.pages.length}');
    final next = TextButton(
      key: const Key('tour-next'),
      onPressed: last ? done : () => setState(() => _i++),
      child: Text(last ? l.tourDone : l.coachNext),
    );
    final close = IconButton(
      key: const Key('tour-close'),
      tooltip: l.dismissTip,
      icon: const Icon(Icons.close_rounded, size: 18),
      onPressed: done,
    );
    final text = Expanded(child: Text(widget.pages[_i].of(lang), key: Key('tour-page-$_i')));
    const icon = ExcludeSemantics(child: Icon(Icons.waving_hand_rounded));
    // One row normally; above 130% text the counter and "next" move to a
    // second line so nothing overflows (ADR 0019).
    final large = MediaQuery.textScalerOf(context).scale(10) > 13;
    return SlsCard(
      key: const Key('tour-card'),
      child: large
          ? Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Row(
                  children: [
                    icon,
                    const SizedBox(width: SlsSpace.md),
                    text,
                    close,
                  ],
                ),
                Wrap(
                  alignment: WrapAlignment.end,
                  crossAxisAlignment: WrapCrossAlignment.center,
                  spacing: SlsSpace.md,
                  children: [counter, next],
                ),
              ],
            )
          : Row(
              children: [
                icon,
                const SizedBox(width: SlsSpace.md),
                text,
                counter,
                next,
                close,
              ],
            ),
    );
  }
}

class _Checklist extends ConsumerWidget {
  const _Checklist({required this.list, required this.onLatest});
  final FirstLabelChecklist list;
  final VoidCallback onLatest;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l = AppLocalizations.of(context);
    final lang = Localizations.localeOf(context).languageCode;
    final t = Theme.of(context).textTheme;
    final c = Theme.of(context).colorScheme;
    return SlsCard(
      key: const Key('checklist'),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            children: [
              Expanded(child: Text(l.checklistTitle, style: t.titleMedium)),
              Text(l.checklistProgress(list.doneCount)),
              IconButton(
                key: const Key('checklist-dismiss'),
                tooltip: l.dismissTip,
                icon: const Icon(Icons.close_rounded, size: 18),
                onPressed: () => ref.read(guidanceMemoryProvider.notifier).dismiss('checklist'),
              ),
            ],
          ),
          LinearProgressIndicator(value: list.progress),
          for (final s in list.steps)
            ListTile(
              key: Key('check-${s.id}'),
              contentPadding: EdgeInsets.zero,
              dense: true,
              leading: Icon(
                s.done ? Icons.check_circle_rounded : Icons.radio_button_unchecked_rounded,
                color: s.done ? c.primary : c.onSurfaceVariant,
              ),
              title: Text(
                s.title.of(lang),
                style: s.done ? const TextStyle(decoration: TextDecoration.lineThrough) : null,
              ),
              trailing: s.done || s != list.current
                  ? null
                  : const Icon(Icons.chevron_right_rounded),
              onTap: s.done ? null : () => s.route == 'latest' ? onLatest() : context.go(s.route),
            ),
        ],
      ),
    );
  }
}
