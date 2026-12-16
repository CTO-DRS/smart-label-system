import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../app/router.dart';
import '../../../designsystem/components.dart';
import '../../../designsystem/glass_surface.dart';
import '../../../designsystem/tokens.dart';
import '../../../shared/l10n/gen/app_localizations.dart';
import '../../templates/presentation/template_card.dart';
import '../application/home_providers.dart';
import 'home_actions.dart';
import 'recent_designs.dart';

/// Smart dashboard: quick actions, suggested templates, recent designs.
class HomePage extends ConsumerWidget {
  const HomePage({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l = AppLocalizations.of(context);
    final actions = HomeActions(context, ref);
    final featured = ref.watch(featuredTemplatesProvider);
    final theme = Theme.of(context);
    return Scaffold(
      body: SafeArea(
        child: CustomScrollView(
          slivers: [
            SliverPadding(
              padding: const EdgeInsets.fromLTRB(
                SlsSpace.xl,
                SlsSpace.xl,
                SlsSpace.xl,
                SlsSpace.md,
              ),
              sliver: SliverToBoxAdapter(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      l.appTitle,
                      style: theme.textTheme.labelLarge?.copyWith(color: theme.colorScheme.primary),
                    ),
                    const SizedBox(height: SlsSpace.xs),
                    Text(
                      l.greeting,
                      style: theme.textTheme.headlineSmall?.copyWith(fontWeight: FontWeight.w700),
                    ),
                    const SizedBox(height: SlsSpace.lg),
                    _QuickActions(actions: actions),
                  ],
                ),
              ),
            ),
            SliverPadding(
              padding: const EdgeInsets.symmetric(horizontal: SlsSpace.xl),
              sliver: SliverToBoxAdapter(
                child: SectionHeader(
                  l.featuredTemplates,
                  action: TextButton(
                    onPressed: () => context.go(Routes.templates),
                    child: Text(l.seeAll),
                  ),
                ),
              ),
            ),
            SliverToBoxAdapter(
              child: SizedBox(
                height: 150,
                child: ListView.separated(
                  padding: const EdgeInsets.symmetric(horizontal: SlsSpace.xl),
                  scrollDirection: Axis.horizontal,
                  itemCount: featured.length,
                  separatorBuilder: (_, _) => const SizedBox(width: SlsSpace.md),
                  itemBuilder: (_, i) => SizedBox(
                    width: 170,
                    child: TemplateCard(
                      template: featured[i],
                      onTap: () => actions.fromTemplate(featured[i]),
                    ),
                  ),
                ),
              ),
            ),
            SliverPadding(
              padding: const EdgeInsets.fromLTRB(
                SlsSpace.xl,
                SlsSpace.xl,
                SlsSpace.xl,
                SlsSpace.sm,
              ),
              sliver: SliverToBoxAdapter(child: SectionHeader(l.recentDesigns)),
            ),
            SliverPadding(
              padding: const EdgeInsets.fromLTRB(SlsSpace.xl, 0, SlsSpace.xl, SlsSpace.xxl),
              sliver: RecentDesignsSliver(actions: actions),
            ),
          ],
        ),
      ),
    );
  }
}

class _QuickActions extends StatelessWidget {
  const _QuickActions({required this.actions});
  final HomeActions actions;

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    final scheme = Theme.of(context).colorScheme;
    final items = [
      (const Key('qa-new'), Icons.add_box_outlined, l.newBlankLabel, actions.newBlank),
      (
        const Key('qa-template'),
        Icons.grid_view,
        l.fromTemplate,
        () => context.go(Routes.templates),
      ),
      (const Key('qa-import'), Icons.file_open_outlined, l.importSlabel, actions.importSlabel),
      (const Key('qa-backup'), Icons.backup_outlined, l.backupNow, actions.backup),
    ];
    return Wrap(
      spacing: SlsSpace.md,
      runSpacing: SlsSpace.md,
      children: [
        for (final (key, icon, label, onTap) in items)
          InkWell(
            key: key,
            borderRadius: BorderRadius.circular(SlsRadius.lg),
            onTap: onTap,
            child: GlassSurface(
              blur: 0,
              padding: const EdgeInsets.symmetric(horizontal: SlsSpace.lg, vertical: SlsSpace.md),
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Icon(icon, color: scheme.primary),
                  const SizedBox(width: SlsSpace.sm),
                  Text(label, style: const TextStyle(fontWeight: FontWeight.w600)),
                ],
              ),
            ),
          ),
      ],
    );
  }
}
