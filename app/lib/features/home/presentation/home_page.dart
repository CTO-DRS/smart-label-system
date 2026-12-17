import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:sls_layout/sls_layout.dart';

import '../../../app/router.dart';
import '../../../designsystem/brand.dart';
import '../../../designsystem/components.dart';
import '../../../designsystem/tokens.dart';
import '../../../shared/l10n/gen/app_localizations.dart';
import '../application/home_providers.dart';
import '../../smart/presentation/guide_card.dart';
import '../../smart/presentation/help_button.dart';
import 'home_actions.dart';
import 'home_bento.dart';
import 'home_hero.dart';
import 'recent_designs.dart';
import 'template_carousel.dart';

/// Dashboard: hero with the last design on a paper roll, quick search, bento
/// actions, template carousel and recent designs.
class HomePage extends ConsumerStatefulWidget {
  const HomePage({super.key});
  @override
  ConsumerState<HomePage> createState() => _HomePageState();
}

class _HomePageState extends ConsumerState<HomePage> {
  final _search = TextEditingController();
  String _q = '';

  @override
  void dispose() {
    _search.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    final actions = HomeActions(context, ref);
    final t = Theme.of(context).textTheme;
    final c = Theme.of(context).colorScheme;
    final recent = ref.watch(recentDesignsProvider).value;
    final last = recent?.firstOrNull;
    final q = _q.trim().toLowerCase();
    final ar = Localizations.localeOf(context).languageCode == 'ar';
    final templates = q.isEmpty
        ? ref.watch(featuredTemplatesProvider)
        : TemplateCatalog.all
              .where(
                (x) =>
                    (ar ? x.nameAr : x.nameEn).toLowerCase().contains(q) || x.sizeLabel.contains(q),
              )
              .toList();
    const pad = EdgeInsets.symmetric(horizontal: SlsSpace.xl);
    Widget box(Widget w, {double top = SlsSpace.xl}) => SliverPadding(
      padding: pad.copyWith(top: top),
      sliver: SliverToBoxAdapter(child: w),
    );
    return Scaffold(
      body: SafeArea(
        bottom: false,
        child: CustomScrollView(
          slivers: [
            box(
              Row(
                children: [
                  const BrandMark(size: 34),
                  const SizedBox(width: SlsSpace.sm),
                  Expanded(child: Text(l.appTitle, style: t.titleMedium)),
                  const HelpButton(screen: 'home'),
                  IconButton(
                    key: const Key('home-settings'),
                    tooltip: l.settings,
                    icon: const Icon(Icons.tune_rounded),
                    onPressed: () => context.go(Routes.settings),
                  ),
                ],
              ),
              top: SlsSpace.md,
            ),
            box(
              HomeHero(
                lastDesign: last?.document,
                onCreate: actions.newBlank,
                onAssistant: () => context.push(Routes.assistant),
                onSmart: () => context.push(Routes.create),
              ),
              top: SlsSpace.md,
            ),
            box(
              TextField(
                key: const Key('home-search'),
                controller: _search,
                onChanged: (v) => setState(() => _q = v),
                textInputAction: TextInputAction.search,
                decoration: InputDecoration(
                  hintText: l.searchHint,
                  prefixIcon: Icon(Icons.search_rounded, color: c.onSurfaceVariant),
                  suffixIcon: _q.isEmpty
                      ? null
                      : IconButton(
                          icon: const Icon(Icons.close_rounded),
                          tooltip: l.cancel,
                          onPressed: () => setState(() {
                            _search.clear();
                            _q = '';
                          }),
                        ),
                ),
              ),
              top: SlsSpace.lg,
            ),
            if (q.isEmpty) box(const HomeGuide(), top: SlsSpace.lg),
            if (q.isEmpty)
              box(
                HomeBento(actions: actions, lastDesignId: last?.id),
                top: SlsSpace.lg,
              ),
            box(
              SectionHeader(
                l.featuredTemplates,
                action: TextButton(
                  onPressed: () => context.go(Routes.templates),
                  child: Text(l.seeAll),
                ),
              ),
            ),
            SliverToBoxAdapter(
              child: templates.isEmpty
                  ? Padding(padding: pad, child: Text(l.emptyTemplatesSearch))
                  : TemplateCarousel(templates: templates, onPick: actions.fromTemplate),
            ),
            box(SectionHeader(l.recentDesigns)),
            SliverPadding(
              padding: const EdgeInsets.fromLTRB(SlsSpace.xl, 0, SlsSpace.xl, 120),
              sliver: RecentDesignsSliver(actions: actions, query: _q),
            ),
          ],
        ),
      ),
    );
  }
}
