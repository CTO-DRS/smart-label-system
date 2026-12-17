import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:intl/intl.dart';

import '../../../app/app_settings.dart';
import '../../../app/router.dart';
import '../../../data/repositories/design_repository.dart';
import '../../../designsystem/brand.dart';
import '../../../designsystem/illustrations.dart';
import '../../../designsystem/label_preview.dart';
import '../../../designsystem/tokens.dart';
import '../../../shared/l10n/gen/app_localizations.dart';
import '../application/home_providers.dart';
import 'home_actions.dart';

/// Recent designs as cards with real rendered thumbnails (cached PNG, or a
/// live render while the cache is empty). [query] filters by name.
class RecentDesignsSliver extends ConsumerWidget {
  const RecentDesignsSliver({super.key, required this.actions, this.query = ''});
  final HomeActions actions;
  final String query;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l = AppLocalizations.of(context);
    final recent = ref.watch(recentDesignsProvider);
    return recent.when(
      loading: () => SliverGrid.builder(
        gridDelegate: _grid,
        itemCount: 4,
        itemBuilder: (_, _) => const Skeleton(height: double.infinity, radius: SlsRadius.lg),
      ),
      error: (e, _) => SliverToBoxAdapter(child: Text(l.operationFailed('$e'))),
      data: (all) {
        final q = query.trim().toLowerCase();
        final items = q.isEmpty ? all : all.where((d) => d.name.toLowerCase().contains(q)).toList();
        if (all.isEmpty) {
          return SliverToBoxAdapter(
            child: Column(
              children: [
                const EmptyIllustration(),
                const SizedBox(height: SlsSpace.md),
                Text(
                  l.noDesignsYet,
                  textAlign: TextAlign.center,
                  style: Theme.of(context).textTheme.bodyMedium,
                ),
                const SizedBox(height: SlsSpace.md),
                FilledButton.icon(
                  onPressed: actions.newBlank,
                  icon: const Icon(Icons.add),
                  label: Text(l.newBlankLabel),
                ),
              ],
            ),
          );
        }
        if (items.isEmpty) {
          return SliverToBoxAdapter(child: Center(child: Text(l.noResults(query))));
        }
        return SliverGrid.builder(
          gridDelegate: _grid,
          itemCount: items.length,
          itemBuilder: (context, i) => _DesignCard(design: items[i], actions: actions),
        );
      },
    );
  }

  static const _grid = SliverGridDelegateWithMaxCrossAxisExtent(
    maxCrossAxisExtent: 240,
    mainAxisExtent: 190,
    crossAxisSpacing: SlsSpace.md,
    mainAxisSpacing: SlsSpace.md,
  );
}

class _DesignCard extends ConsumerWidget {
  const _DesignCard({required this.design, required this.actions});
  final DesignSummary design;
  final HomeActions actions;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final unit = ref.watch(appSettingsProvider.select((s) => s.unit));
    final l = AppLocalizations.of(context);
    final c = Theme.of(context).colorScheme;
    final t = Theme.of(context).textTheme;
    final d = design;
    final fmt = DateFormat.MMMd(Localizations.localeOf(context).languageCode).add_Hm();
    final thumb = d.thumbnail != null
        ? Image.memory(
            d.thumbnail!,
            fit: BoxFit.contain,
            gaplessPlayback: true,
            semanticLabel: d.name,
          )
        : d.document != null
        ? LabelPreview(document: d.document!)
        : const Icon(Icons.label_outline);
    return PressableScale(
      key: ValueKey('design-${d.id}'),
      semanticLabel: d.name,
      onTap: () => context.go(Routes.editor(d.id)),
      child: Container(
        decoration: BoxDecoration(
          color: c.surfaceContainerLow,
          borderRadius: BorderRadius.circular(SlsRadius.lg),
          border: Border.all(color: c.outlineVariant),
        ),
        clipBehavior: Clip.antiAlias,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Expanded(
              child: Container(
                color: c.surfaceContainerHigh,
                padding: const EdgeInsets.all(SlsSpace.sm),
                child: Hero(tag: 'design-${d.id}', child: thumb),
              ),
            ),
            Padding(
              padding: const EdgeInsetsDirectional.fromSTEB(
                SlsSpace.md,
                SlsSpace.xs,
                0,
                SlsSpace.xs,
              ),
              child: Row(
                children: [
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          d.name,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: t.titleSmall,
                        ),
                        Text(
                          '${formatSize(d.width, d.height, unit)}${unit == LengthUnit.mm ? ' ${l.mm}' : ''} · ${fmt.format(d.updatedAt)}',
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: t.bodySmall,
                        ),
                      ],
                    ),
                  ),
                  PopupMenuButton<String>(
                    tooltip: l.open,
                    onSelected: (v) {
                      if (v == 'open') context.go(Routes.editor(d.id));
                      if (v == 'print') context.push('/print/${d.id}');
                      if (v == 'batch') context.push(Routes.batch(d.id));
                      if (v == 'delete') actions.delete(d.id);
                    },
                    itemBuilder: (_) => [
                      PopupMenuItem(value: 'open', child: Text(l.open)),
                      PopupMenuItem(value: 'print', child: Text(l.print)),
                      PopupMenuItem(value: 'batch', child: Text(l.batchPrint)),
                      PopupMenuItem(value: 'delete', child: Text(l.delete)),
                    ],
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
