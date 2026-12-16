import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:intl/intl.dart';
import 'package:sls_core/sls_core.dart';

import '../../../app/router.dart';
import '../../../designsystem/components.dart';
import '../../../designsystem/tokens.dart';
import '../../../shared/l10n/gen/app_localizations.dart';
import '../application/home_providers.dart';
import 'home_actions.dart';

class RecentDesignsSliver extends ConsumerWidget {
  const RecentDesignsSliver({super.key, required this.actions});
  final HomeActions actions;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l = AppLocalizations.of(context);
    final recent = ref.watch(recentDesignsProvider);
    return recent.when(
      loading: () => const SliverToBoxAdapter(child: Center(child: CircularProgressIndicator())),
      error: (e, _) => SliverToBoxAdapter(child: Text(l.operationFailed('$e'))),
      data: (items) {
        if (items.isEmpty) {
          return SliverToBoxAdapter(
            child: EmptyState(
              icon: Icons.label_outline,
              message: l.noDesignsYet,
              action: FilledButton.icon(
                onPressed: actions.newBlank,
                icon: const Icon(Icons.add),
                label: Text(l.newBlankLabel),
              ),
            ),
          );
        }
        final fmt = DateFormat.yMMMd(Localizations.localeOf(context).languageCode).add_Hm();
        return SliverGrid.builder(
          gridDelegate: const SliverGridDelegateWithMaxCrossAxisExtent(
            maxCrossAxisExtent: 320,
            mainAxisExtent: 88,
            crossAxisSpacing: SlsSpace.md,
            mainAxisSpacing: SlsSpace.md,
          ),
          itemCount: items.length,
          itemBuilder: (context, i) {
            final d = items[i];
            return Card(
              key: ValueKey('design-${d.id}'),
              clipBehavior: Clip.antiAlias,
              child: InkWell(
                onTap: () => context.go(Routes.editor(d.id)),
                child: Padding(
                  padding: const EdgeInsets.all(SlsSpace.md),
                  child: Row(
                    children: [
                      LabelSizeGlyph(width: d.width, height: d.height, box: 48),
                      const SizedBox(width: SlsSpace.md),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            Text(
                              d.name,
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: const TextStyle(fontWeight: FontWeight.w600),
                            ),
                            Text(
                              '${formatMm(Hmm(d.width))}×${formatMm(Hmm(d.height))} mm · ${fmt.format(d.updatedAt)}',
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: Theme.of(context).textTheme.bodySmall,
                            ),
                          ],
                        ),
                      ),
                      PopupMenuButton<String>(
                        onSelected: (v) {
                          if (v == 'open') context.go(Routes.editor(d.id));
                          if (v == 'delete') actions.delete(d.id);
                        },
                        itemBuilder: (_) => [
                          PopupMenuItem(value: 'open', child: Text(l.open)),
                          PopupMenuItem(value: 'delete', child: Text(l.delete)),
                        ],
                      ),
                    ],
                  ),
                ),
              ),
            );
          },
        );
      },
    );
  }
}
