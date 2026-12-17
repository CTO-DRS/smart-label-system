import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:sls_assistant/sls_assistant.dart';

import '../../../app/router.dart';
import '../../../designsystem/brand.dart';
import '../../../designsystem/label_preview.dart';
import '../../../designsystem/tokens.dart';
import '../../../shared/l10n/gen/app_localizations.dart';
import '../application/assistant_controller.dart';
import 'plan_view.dart';
import '../../smart/presentation/help_button.dart';

/// Request → plan → create design → editor (which opens the review sheet).
/// Everything runs on the device; nothing prints from here.
class AssistantPage extends ConsumerStatefulWidget {
  const AssistantPage({super.key, this.initial});
  final String? initial;

  @override
  ConsumerState<AssistantPage> createState() => _AssistantPageState();
}

class _AssistantPageState extends ConsumerState<AssistantPage> {
  late final _input = TextEditingController(text: widget.initial ?? '');

  @override
  void initState() {
    super.initState();
    final q = widget.initial?.trim() ?? '';
    if (q.isNotEmpty) {
      WidgetsBinding.instance.addPostFrameCallback((_) => _ask(q));
    }
  }

  @override
  void dispose() {
    _input.dispose();
    super.dispose();
  }

  void _ask(String q) {
    FocusScope.of(context).unfocus();
    ref.read(assistantControllerProvider.notifier).interpret(q);
  }

  Future<void> _run(AssistantPlan plan) async {
    final ctrl = ref.read(assistantControllerProvider.notifier);
    if (ref.read(assistantControllerProvider).createsDesign) {
      final id = await ctrl.createDesign();
      if (id != null && mounted) context.go('${Routes.editor(id)}?review=1');
      return;
    }
    final kinds = plan.steps.map((s) => s.kind).toSet();
    if (!mounted) return;
    if (kinds.contains(PlanStepKind.importData)) {
      context.go(Routes.data);
    } else {
      context.go(Routes.home);
    }
  }

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    final t = Theme.of(context).textTheme;
    final c = Theme.of(context).colorScheme;
    final s = ref.watch(assistantControllerProvider);
    final plan = s.plan;
    final examples = [l.assistantExample1, l.assistantExample2, l.assistantExample3];
    return Scaffold(
      appBar: AppBar(
        leading: IconButton(
          icon: const BackButtonIcon(),
          tooltip: MaterialLocalizations.of(context).backButtonTooltip,
          onPressed: () => context.canPop() ? context.pop() : context.go(Routes.home),
        ),
        title: Text(l.assistantTitle),
        actions: const [HelpButton(screen: 'assistant')],
      ),
      body: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 720),
          child: ListView(
            padding: const EdgeInsets.fromLTRB(
              SlsSpace.xl,
              SlsSpace.sm,
              SlsSpace.xl,
              SlsSpace.xxxl,
            ),
            children: [
              _OfflineBadge(text: l.assistantOffline),
              const SizedBox(height: SlsSpace.lg),
              TextField(
                key: const Key('assistant-input'),
                controller: _input,
                minLines: 2,
                maxLines: 5,
                textInputAction: TextInputAction.send,
                onSubmitted: _ask,
                style: t.bodyLarge,
                decoration: InputDecoration(
                  hintText: l.assistantHint,
                  hintMaxLines: 3,
                  suffixIcon: Padding(
                    padding: const EdgeInsetsDirectional.only(end: SlsSpace.xs),
                    child: IconButton.filled(
                      key: const Key('assistant-send'),
                      tooltip: l.assistantSend,
                      onPressed: s.busy ? null : () => _ask(_input.text),
                      icon: const Icon(Icons.arrow_upward_rounded),
                    ),
                  ),
                ),
              ),
              const SizedBox(height: SlsSpace.md),
              Wrap(
                spacing: SlsSpace.sm,
                runSpacing: SlsSpace.sm,
                children: [
                  for (final (i, e) in examples.indexed)
                    ActionChip(
                      key: Key('example-$i'),
                      avatar: Icon(Icons.bolt_rounded, size: 16, color: c.primary),
                      label: Text(e, maxLines: 1, overflow: TextOverflow.ellipsis),
                      onPressed: () {
                        _input.text = e;
                        _ask(e);
                      },
                    ),
                ],
              ),
              const SizedBox(height: SlsSpace.xl),
              if (s.busy) const LinearProgressIndicator(),
              if (plan != null && !plan.understood)
                _NotUnderstood(plan: plan, title: l.notUnderstood),
              if (plan != null && plan.understood) ...[
                _Card(child: PlanView(plan: plan)),
                if (s.preview != null) ...[
                  const SizedBox(height: SlsSpace.lg),
                  _Card(
                    child: AspectRatio(
                      aspectRatio: 16 / 9,
                      child: LabelPreview(
                        key: const Key('assistant-preview'),
                        document: s.preview!,
                      ),
                    ),
                  ),
                ],
                const SizedBox(height: SlsSpace.lg),
                Row(
                  children: [
                    Icon(Icons.visibility_outlined, size: 18, color: c.onSurfaceVariant),
                    const SizedBox(width: SlsSpace.sm),
                    Expanded(child: Text(l.previewBeforePrint, style: t.bodySmall)),
                  ],
                ),
                const SizedBox(height: SlsSpace.lg),
                PressableScale(
                  key: const Key('assistant-run'),
                  semanticLabel: s.createsDesign ? l.assistantCreate : l.runPlan,
                  onTap: s.busy ? null : () => _run(plan),
                  child: AccentSurface(
                    radius: SlsRadius.md,
                    padding: const EdgeInsets.symmetric(vertical: SlsSpace.lg),
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        const Icon(Icons.auto_awesome_rounded, color: SlsColors.ink),
                        const SizedBox(width: SlsSpace.sm),
                        Text(
                          s.createsDesign ? l.assistantCreate : l.runPlan,
                          style: t.titleMedium?.copyWith(color: SlsColors.ink),
                        ),
                      ],
                    ),
                  ),
                ),
              ],
            ],
          ),
        ),
      ),
    );
  }
}

class _OfflineBadge extends StatelessWidget {
  const _OfflineBadge({required this.text});
  final String text;
  @override
  Widget build(BuildContext context) {
    final c = Theme.of(context).colorScheme;
    return Align(
      alignment: AlignmentDirectional.centerStart,
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: SlsSpace.md, vertical: SlsSpace.xs),
        decoration: BoxDecoration(
          color: c.secondaryContainer,
          borderRadius: BorderRadius.circular(SlsRadius.pill),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(Icons.wifi_off_rounded, size: 16, color: c.onSecondaryContainer),
            const SizedBox(width: SlsSpace.xs),
            Flexible(
              child: Text(
                text,
                style: Theme.of(
                  context,
                ).textTheme.labelMedium?.copyWith(color: c.onSecondaryContainer),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _Card extends StatelessWidget {
  const _Card({required this.child});
  final Widget child;
  @override
  Widget build(BuildContext context) => Container(
    padding: const EdgeInsets.all(SlsSpace.lg),
    decoration: BoxDecoration(
      color: Theme.of(context).colorScheme.surfaceContainerLow,
      borderRadius: BorderRadius.circular(SlsRadius.lg),
      border: Border.all(color: Theme.of(context).colorScheme.outlineVariant),
    ),
    child: child,
  );
}

class _NotUnderstood extends StatelessWidget {
  const _NotUnderstood({required this.plan, required this.title});
  final AssistantPlan plan;
  final String title;
  @override
  Widget build(BuildContext context) {
    final c = Theme.of(context).colorScheme;
    return Container(
      key: const Key('assistant-not-understood'),
      padding: const EdgeInsets.all(SlsSpace.lg),
      decoration: BoxDecoration(
        color: c.errorContainer,
        borderRadius: BorderRadius.circular(SlsRadius.lg),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            title,
            style: TextStyle(color: c.onErrorContainer, fontWeight: FontWeight.w700),
          ),
          for (final q in plan.questions)
            Padding(
              padding: const EdgeInsets.only(top: SlsSpace.xs),
              child: Text(q, style: TextStyle(color: c.onErrorContainer)),
            ),
        ],
      ),
    );
  }
}
