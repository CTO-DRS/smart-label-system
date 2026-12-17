import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:sls_assistant/sls_assistant.dart';

import '../../../designsystem/label_preview.dart';
import '../../../designsystem/surfaces.dart';
import '../../../designsystem/tokens.dart';
import '../../../shared/l10n/gen/app_localizations.dart';
import '../../library/presentation/product_picker.dart';
import '../../scan/barcode_scanner.dart';
import '../application/smart_providers.dart';
import 'wizard_product.dart';
import 'help_button.dart';
import 'question_input.dart';
import 'wizard_results.dart';

/// «إنشاء ذكي» at /create: one question per screen with a progress bar,
/// back/skip, a live mini preview and, at the end, a scored variant picker.
class WizardPage extends ConsumerStatefulWidget {
  const WizardPage({super.key});
  @override
  ConsumerState<WizardPage> createState() => _WizardPageState();
}

class _WizardPageState extends ConsumerState<WizardPage> {
  WizardSession? _s;
  Object? _draft;

  void _enter(WizardSession s) {
    final q = s.question;
    if (s.isDone && !(_s?.isDone ?? false)) {
      ref.read(guidanceMemoryProvider.notifier).master('wizard');
    }
    setState(() {
      _s = s;
      _draft = q == null ? null : (s.answers[q.id] ?? s.defaultFor(q));
    });
  }

  static bool _empty(Object? v) => switch (v) {
    null => true,
    final String s => s.trim().isEmpty,
    final Map m => m.values.every((x) => x == null || '$x'.trim().isEmpty),
    _ => false,
  };

  void _next() {
    final s = _s!;
    final q = s.question!;
    final skip = _empty(_draft) && q.skippable;
    _enter(skip ? s.skip() : s.answer(_draft));
  }

  Future<void> _scan() async {
    final r = await scanAndLookup(context, ref);
    final s = _s;
    if (r == null || s == null || !mounted) return;
    if (r.product != null) {
      _enter(s.prefill(wizardAnswersOf(r.product!)));
    } else {
      setState(() => _draft = barcodeAnswerOf(r.code));
    }
  }

  Map<String, Object?> get _live {
    final s = _s!;
    final q = s.question;
    return {...s.effectiveAnswers, if (q != null && !_empty(_draft)) q.id: _draft};
  }

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    final graph = ref.watch(questionGraphProvider).value;
    final previous = ref.watch(lastWizardAnswersProvider).value;
    if (_s == null && graph != null && previous != null) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (mounted && _s == null) _enter(WizardSession.start(graph, previous: previous));
      });
    }
    final s = _s;
    return Scaffold(
      appBar: AppBar(
        leading: IconButton(
          key: const Key('wizard-close'),
          icon: const Icon(Icons.close_rounded),
          tooltip: MaterialLocalizations.of(context).closeButtonTooltip,
          onPressed: () => context.go('/'),
        ),
        title: Text(l.smartCreate),
        actions: [
          if (s != null && !s.isDone)
            IconButton(
              key: const Key('wizard-pick-product'),
              tooltip: l.pickProduct,
              icon: const Icon(Icons.inventory_2_outlined),
              onPressed: () async {
                final p = await pickProduct(context, ref);
                if (p != null && _s != null) _enter(_s!.prefill(wizardAnswersOf(p)));
              },
            ),
          const HelpButton(screen: 'create'),
        ],
      ),
      body: s == null
          ? const Center(child: CircularProgressIndicator())
          : s.isDone
          ? WizardResults(session: s, onBack: () => _enter(s.back()))
          : _question(context, s),
    );
  }

  Widget _question(BuildContext context, WizardSession s) {
    final l = AppLocalizations.of(context);
    final t = Theme.of(context).textTheme;
    final lang = Localizations.localeOf(context).languageCode;
    final q = s.question!;
    final n = s.history.length + 1;
    final total = s.history.length + s.pathAhead().length;
    final dpi = ref.watch(printerFactsProvider).dpi;
    final preview = LayoutVariantEngine.generate(
      WizardAnswers.fromMap(_live),
      id: 'preview',
      dpi: dpi,
      max: 2,
    ).first.document;
    final lastStep = s.pathAhead().length <= 1;
    return SafeArea(
      top: false,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          LinearProgressIndicator(key: const Key('wizard-progress'), value: s.progress),
          Expanded(
            child: Center(
              child: ConstrainedBox(
                constraints: const BoxConstraints(maxWidth: 640),
                child: ListView(
                  padding: const EdgeInsets.all(SlsSpace.xl),
                  children: [
                    Text(l.wizardStep(n, total), style: t.labelLarge),
                    const SizedBox(height: SlsSpace.sm),
                    Text(
                      q.titleFor(s.answers).of(lang),
                      key: const Key('wizard-title'),
                      style: t.headlineSmall,
                    ),
                    if (q.help != null) ...[
                      const SizedBox(height: SlsSpace.xs),
                      Text(q.help!.of(lang), style: t.bodyMedium),
                    ],
                    const SizedBox(height: SlsSpace.lg),
                    QuestionInput(
                      key: ValueKey('q-${q.id}'),
                      question: q,
                      value: _draft,
                      onChanged: (v) => setState(() => _draft = v),
                      onSubmit: _next,
                      onScan: ref.watch(barcodeScannerProvider).available ? _scan : null,
                    ),
                    const SizedBox(height: SlsSpace.xl),
                    Text(l.wizardPreview, style: t.labelLarge),
                    const SizedBox(height: SlsSpace.sm),
                    SlsCard(
                      padding: const EdgeInsets.all(SlsSpace.sm),
                      child: SizedBox(
                        height: 150,
                        child: LabelPreview(key: const Key('wizard-preview'), document: preview),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
          Padding(
            padding: const EdgeInsets.fromLTRB(SlsSpace.xl, SlsSpace.sm, SlsSpace.xl, SlsSpace.lg),
            child: Row(
              children: [
                if (s.canGoBack)
                  TextButton.icon(
                    key: const Key('wizard-back'),
                    onPressed: () => _enter(s.back()),
                    icon: const BackButtonIcon(),
                    label: Text(l.wizardBack),
                  ),
                const Spacer(),
                if (q.skippable)
                  TextButton(
                    key: const Key('wizard-skip'),
                    onPressed: () => _enter(s.skip()),
                    child: Text(l.wizardSkip),
                  ),
                const SizedBox(width: SlsSpace.sm),
                FilledButton(
                  key: const Key('wizard-next'),
                  onPressed: _next,
                  child: Text(lastStep ? l.wizardFinish : l.wizardNext),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
