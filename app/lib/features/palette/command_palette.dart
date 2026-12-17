import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:sls_assistant/sls_assistant.dart';

import '../../app/router.dart';
import '../../designsystem/tokens.dart';
import '../../shared/l10n/gen/app_localizations.dart';
import '../files/file_open_service.dart';
import '../home/application/print_last.dart';
import '../home/presentation/home_actions.dart';
import '../library/application/library_providers.dart';
import '../library/presentation/product_form.dart';
import '../smart/application/smart_providers.dart';
import 'palette_entries.dart';

/// Ctrl+K: fuzzy search over commands, pages, recent files, designs and
/// products (Arabic and English). [context] must be under the navigator.
Future<void> showCommandPalette(
  BuildContext context,
  WidgetRef ref, {
  String location = '/',
}) async {
  final entries = await paletteEntries(ref);
  if (!context.mounted) return;
  final picked = await showDialog<PaletteEntry>(
    context: context,
    builder: (_) => CommandPalette(entries: entries),
  );
  if (picked == null || !context.mounted) return;
  ref.read(guidanceMemoryProvider.notifier).master('palette');
  await runPaletteEntry(context, ref, picked, location: location);
}

Future<void> runPaletteEntry(
  BuildContext context,
  WidgetRef ref,
  PaletteEntry e, {
  String location = '/',
}) async {
  final id = e.id;
  final colon = id.indexOf(':');
  final kind = id.substring(0, colon), arg = id.substring(colon + 1);
  switch (kind) {
    case 'go':
      context.go(arg);
    case 'design':
      context.go(Routes.editor(arg));
    case 'file':
      await FileOpener(context, ref, location: location).openPath(arg);
    case 'product':
      final p = await ref.read(productRepositoryProvider).get(arg);
      if (p != null && context.mounted) await showProductForm(context, product: p);
    case 'act':
      switch (arg) {
        case 'new':
          await HomeActions(context, ref).newBlank();
        case 'open':
          await FileOpener(context, ref, location: location).pickAndOpen();
        case 'printLast':
          await printLastLabel(context, ref);
        case 'addProduct':
          await showProductForm(context);
      }
  }
}

class CommandPalette extends StatefulWidget {
  const CommandPalette({super.key, required this.entries});
  final List<PaletteEntry> entries;
  @override
  State<CommandPalette> createState() => _CommandPaletteState();
}

class _CommandPaletteState extends State<CommandPalette> {
  String _q = '';
  int _sel = 0;

  List<PaletteHit> get _hits {
    final pool = _q.trim().isEmpty
        ? widget.entries.where(
            (e) => const {PaletteKind.action, PaletteKind.route, PaletteKind.file}.contains(e.kind),
          )
        : widget.entries;
    return PaletteSearch.search(_q, pool, limit: 40);
  }

  IconData _icon(PaletteKind k) => switch (k) {
    PaletteKind.action => Icons.bolt_rounded,
    PaletteKind.route => Icons.arrow_outward_rounded,
    PaletteKind.file => Icons.insert_drive_file_outlined,
    PaletteKind.design => Icons.label_outline_rounded,
    PaletteKind.product => Icons.inventory_2_outlined,
  };

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    final ar = Localizations.localeOf(context).languageCode == 'ar';
    final t = Theme.of(context).textTheme;
    final hits = _hits;
    final sel = hits.isEmpty ? -1 : _sel.clamp(0, hits.length - 1);
    void pick(int i) => Navigator.pop(context, hits[i].entry);
    return Dialog(
      key: const Key('palette'),
      alignment: const Alignment(0, -0.6),
      insetPadding: const EdgeInsets.all(SlsSpace.lg),
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 620, maxHeight: 520),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            CallbackShortcuts(
              bindings: {
                const SingleActivator(LogicalKeyboardKey.arrowDown): () =>
                    setState(() => _sel = (sel + 1).clamp(0, hits.length - 1)),
                const SingleActivator(LogicalKeyboardKey.arrowUp): () =>
                    setState(() => _sel = (sel - 1).clamp(0, hits.length - 1)),
              },
              child: Padding(
                padding: const EdgeInsets.all(SlsSpace.md),
                child: TextField(
                  key: const Key('palette-input'),
                  autofocus: true,
                  decoration: InputDecoration(
                    hintText: l.paletteHint,
                    prefixIcon: const Icon(Icons.search_rounded),
                  ),
                  onChanged: (v) => setState(() {
                    _q = v;
                    _sel = 0;
                  }),
                  onSubmitted: (_) => sel >= 0 ? pick(sel) : null,
                ),
              ),
            ),
            const Divider(height: 1),
            Flexible(
              child: hits.isEmpty
                  ? Padding(
                      padding: const EdgeInsets.all(SlsSpace.xl),
                      child: Text(l.paletteEmpty, style: t.bodyMedium),
                    )
                  : ListView.builder(
                      shrinkWrap: true,
                      itemCount: hits.length,
                      itemBuilder: (_, i) {
                        final e = hits[i].entry;
                        return ListTile(
                          key: Key('palette-item-${e.id}'),
                          dense: true,
                          selected: i == sel,
                          leading: Icon(_icon(e.kind)),
                          title: Text(
                            ar ? e.titleAr : e.titleEn,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                          ),
                          subtitle: e.subtitle == null
                              ? null
                              : Text(e.subtitle!, maxLines: 1, overflow: TextOverflow.ellipsis),
                          trailing: e.shortcut == null
                              ? null
                              : Text(e.shortcut!, style: t.labelSmall),
                          onTap: () => pick(i),
                        );
                      },
                    ),
            ),
          ],
        ),
      ),
    );
  }
}
