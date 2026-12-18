import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:sls_assistant/sls_assistant.dart';
import 'package:sls_core/sls_core.dart';
import 'package:uuid/uuid.dart';

import '../../../app/providers.dart';
import '../../../app/router.dart';
import '../../../designsystem/label_preview.dart';
import '../../../designsystem/surfaces.dart';
import '../../../designsystem/tokens.dart';
import '../../../shared/l10n/gen/app_localizations.dart';
import '../../designs/design_service.dart';
import '../application/smart_providers.dart';
import 'size_suggestion_card.dart';
import 'tip_banner.dart';

/// The 2–3 scored layouts at the end of the wizard, with «افتح في المحرر»,
/// «اطبع الآن» and «احفظ كقالب».
class WizardResults extends ConsumerStatefulWidget {
  const WizardResults({super.key, required this.session, required this.onBack});
  final WizardSession session;
  final VoidCallback onBack;
  @override
  ConsumerState<WizardResults> createState() => _WizardResultsState();
}

class _WizardResultsState extends ConsumerState<WizardResults> {
  int _pick = 0;
  bool _busy = false;

  /// The picked variant after «طبّق المقاس» (cleared when the pick changes).
  LabelDocument? _sized;

  Future<void> _finish(LabelDocument doc, String how) async {
    if (_busy) return;
    setState(() => _busy = true);
    final svc = ref.read(designServiceProvider);
    final answers = widget.session.effectiveAnswers;
    await ref.read(settingsRepositoryProvider).write(SmartKeys.lastWizard, answers);
    final copy = doc.copyWith(id: const Uuid().v4());
    if (how == 'template') {
      await svc.saveAsTemplate(copy);
      await ref.read(guidanceMemoryProvider.notifier).master('template');
      if (!mounted) return;
      setState(() => _busy = false);
      final l = AppLocalizations.of(context);
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(l.templateSaved)));
      return;
    }
    final id = await svc.createDocument(copy);
    if (!mounted) return;
    context.go(how == 'print' ? '/print/$id' : Routes.editor(id));
  }

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    final t = Theme.of(context).textTheme;
    final lang = Localizations.localeOf(context).languageCode;
    final pf = ref.watch(printerFactsProvider);
    final variants = LayoutVariantEngine.generate(
      WizardAnswers.fromMap(widget.session.effectiveAnswers),
      id: 'wizard',
      dpi: pf.dpi,
    );
    final pick = _pick.clamp(0, variants.length - 1);
    final doc = _sized ?? variants[pick].document;
    final facts = documentFacts(doc, printerLanguage: pf.language, stockW: pf.w, stockH: pf.h)
      ..[Facts.printerLanguage] = pf.language?.toUpperCase();
    final wide = MediaQuery.sizeOf(context).width >= SlsBreakpoints.medium;
    final cards = [
      for (final (i, v) in variants.indexed)
        _VariantCard(
          v: v,
          document: i == pick ? doc : v.document,
          best: i == 0,
          selected: i == pick,
          lang: lang,
          onTap: () => setState(() {
            _pick = i;
            _sized = null;
          }),
        ),
    ];
    return SafeArea(
      top: false,
      child: ListView(
        padding: const EdgeInsets.all(SlsSpace.xl),
        children: [
          Text(l.wizardPickVariant, key: const Key('wizard-results'), style: t.headlineSmall),
          const SizedBox(height: SlsSpace.lg),
          if (wide)
            Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                for (final c in cards)
                  Expanded(
                    child: Padding(
                      padding: const EdgeInsetsDirectional.only(end: SlsSpace.md),
                      child: c,
                    ),
                  ),
              ],
            )
          else
            for (final c in cards)
              Padding(
                padding: const EdgeInsets.only(bottom: SlsSpace.md),
                child: c,
              ),
          SizeSuggestionCard(document: doc, onApply: (d) => setState(() => _sized = d)),
          const SizedBox(height: SlsSpace.md),
          TipBanner(facts: facts, screen: 'print'),
          const SizedBox(height: SlsSpace.lg),
          Wrap(
            spacing: SlsSpace.sm,
            runSpacing: SlsSpace.sm,
            children: [
              FilledButton.icon(
                key: const Key('wizard-print'),
                onPressed: _busy ? null : () => _finish(doc, 'print'),
                icon: const Icon(Icons.print_rounded),
                label: Text(l.printNow),
              ),
              OutlinedButton.icon(
                key: const Key('wizard-open'),
                onPressed: _busy ? null : () => _finish(doc, 'editor'),
                icon: const Icon(Icons.edit_rounded),
                label: Text(l.openInEditor),
              ),
              OutlinedButton.icon(
                key: const Key('wizard-template'),
                onPressed: _busy ? null : () => _finish(doc, 'template'),
                icon: const Icon(Icons.bookmark_add_outlined),
                label: Text(l.saveAsTemplate),
              ),
              TextButton.icon(
                key: const Key('wizard-back'),
                onPressed: widget.onBack,
                icon: const BackButtonIcon(),
                label: Text(l.wizardBack),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class _VariantCard extends StatelessWidget {
  const _VariantCard({
    required this.v,
    required this.document,
    required this.best,
    required this.selected,
    required this.lang,
    required this.onTap,
  });
  final LayoutVariant v;
  final LabelDocument document;
  final bool best, selected;
  final String lang;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    final c = Theme.of(context).colorScheme;
    return SlsCard(
      key: Key('variant-${v.key}'),
      onTap: onTap,
      color: selected ? c.primaryContainer : null,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          SizedBox(height: 140, child: LabelPreview(document: document)),
          const SizedBox(height: SlsSpace.sm),
          Row(
            children: [
              if (selected) Icon(Icons.check_circle_rounded, color: c.primary, size: 20),
              if (selected) const SizedBox(width: SlsSpace.xs),
              Expanded(child: Text(v.name.of(lang), style: Theme.of(context).textTheme.titleSmall)),
              if (best) Chip(label: Text(l.wizardBest), visualDensity: VisualDensity.compact),
              const SizedBox(width: SlsSpace.xs),
              Text(l.wizardScore(v.score.total)),
            ],
          ),
        ],
      ),
    );
  }
}
