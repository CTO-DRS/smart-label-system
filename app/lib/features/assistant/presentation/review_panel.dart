import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:sls_assistant/sls_assistant.dart';
import 'package:sls_core/sls_core.dart';

import '../../../designsystem/brand.dart';
import '../../../designsystem/tokens.dart';
import '../../../shared/l10n/gen/app_localizations.dart';
import '../../editor/application/editor_controller.dart';

/// Offline design review of the open design: every advisor note with a
/// one-tap fix where one exists, plus "fix all". Fixes go through the editor
/// as undoable steps. Tapping a note selects its element on the canvas.
class ReviewPanel extends ConsumerWidget {
  const ReviewPanel({super.key, required this.designId, this.scroll});
  final String designId;
  final ScrollController? scroll;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l = AppLocalizations.of(context);
    final t = Theme.of(context).textTheme;
    final doc = ref.watch(editorControllerProvider(designId)).document;
    if (doc == null) return const SizedBox.shrink();
    final ctrl = ref.read(editorControllerProvider(designId).notifier);
    final ar = Localizations.localeOf(context).languageCode == 'ar';
    final notes = reviewOf(doc);
    final fixable = notes.where((s) => s.fixable).length;
    return ListView(
      key: const Key('review-panel'),
      controller: scroll,
      padding: const EdgeInsets.fromLTRB(SlsSpace.lg, SlsSpace.sm, SlsSpace.lg, SlsSpace.xl),
      children: [
        Row(
          children: [
            const Icon(Icons.auto_awesome_rounded, size: 20),
            const SizedBox(width: SlsSpace.sm),
            Expanded(child: Text(l.suggestions, style: t.titleMedium)),
            if (fixable > 1)
              FilledButton.tonalIcon(
                key: const Key('review-fix-all'),
                onPressed: () => ctrl.replaceDocument(DesignAdvisor.applyAll(doc)),
                icon: const Icon(Icons.auto_fix_high_rounded, size: 18),
                label: Text(l.applyAllFixes),
              ),
          ],
        ),
        const SizedBox(height: SlsSpace.md),
        if (notes.isEmpty)
          _AllGood(text: l.noSuggestions)
        else
          for (final s in notes)
            Padding(
              padding: const EdgeInsets.only(bottom: SlsSpace.sm),
              child: _NoteCard(
                note: s,
                text: adviceMessage(s, arabic: ar),
                fixLabel: l.applyFix,
                onSelect: s.elementId == null ? null : () => ctrl.select([s.elementId!]),
                onFix: s.fixable ? () => ctrl.replaceDocument(s.fix!(doc)) : null,
              ),
            ),
      ],
    );
  }
}

LabelDocument? _lastDoc;
List<Suggestion> _lastNotes = const [];

/// Advisor notes for [doc], cached for the last document (the editor
/// rebuilds on every drag frame; the document instance only changes on edits).
List<Suggestion> reviewOf(LabelDocument doc) {
  if (!identical(doc, _lastDoc)) {
    _lastNotes = DesignAdvisor.review(doc);
    _lastDoc = doc;
  }
  return _lastNotes;
}

/// Opens [ReviewPanel] as a draggable sheet (phones / narrow windows).
Future<void> showReviewSheet(BuildContext context, String designId) => showModalBottomSheet<void>(
  context: context,
  isScrollControlled: true,
  builder: (_) => DraggableScrollableSheet(
    expand: false,
    initialChildSize: 0.55,
    maxChildSize: 0.9,
    builder: (_, sc) => ReviewPanel(designId: designId, scroll: sc),
  ),
);

class _NoteCard extends StatelessWidget {
  const _NoteCard({
    required this.note,
    required this.text,
    required this.fixLabel,
    this.onSelect,
    this.onFix,
  });
  final Suggestion note;
  final String text, fixLabel;
  final VoidCallback? onSelect, onFix;

  @override
  Widget build(BuildContext context) {
    final c = Theme.of(context).colorScheme;
    final (icon, color) = switch (note.level) {
      AdviceLevel.error => (Icons.error_rounded, c.error),
      AdviceLevel.warning => (Icons.warning_amber_rounded, c.tertiary),
      AdviceLevel.info => (Icons.info_outline_rounded, c.primary),
    };
    return Material(
      color: c.surfaceContainerHigh,
      borderRadius: BorderRadius.circular(SlsRadius.md),
      child: InkWell(
        key: Key('note-${note.code}-${note.elementId ?? 'doc'}'),
        borderRadius: BorderRadius.circular(SlsRadius.md),
        onTap: onSelect == null
            ? null
            : () {
                tapHaptic();
                onSelect!();
              },
        child: Padding(
          padding: const EdgeInsets.all(SlsSpace.md),
          child: Row(
            children: [
              Icon(icon, color: color, size: 22),
              const SizedBox(width: SlsSpace.md),
              Expanded(child: Text(text, style: Theme.of(context).textTheme.bodyMedium)),
              if (onFix != null) ...[
                const SizedBox(width: SlsSpace.sm),
                TextButton(
                  key: Key('fix-${note.code}-${note.elementId ?? 'doc'}'),
                  onPressed: onFix,
                  child: Text(fixLabel),
                ),
              ],
            ],
          ),
        ),
      ),
    );
  }
}

class _AllGood extends StatelessWidget {
  const _AllGood({required this.text});
  final String text;
  @override
  Widget build(BuildContext context) {
    final c = Theme.of(context).colorScheme;
    return Container(
      padding: const EdgeInsets.all(SlsSpace.lg),
      decoration: BoxDecoration(
        color: c.primaryContainer,
        borderRadius: BorderRadius.circular(SlsRadius.md),
      ),
      child: Row(
        children: [
          Icon(Icons.verified_rounded, color: c.onPrimaryContainer),
          const SizedBox(width: SlsSpace.md),
          Expanded(
            child: Text(text, style: TextStyle(color: c.onPrimaryContainer)),
          ),
        ],
      ),
    );
  }
}
