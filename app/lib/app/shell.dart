import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../designsystem/brand.dart';
import '../designsystem/glass_surface.dart';
import '../designsystem/tokens.dart';
import '../features/home/presentation/create_sheet.dart';
import '../features/lan/application/lan_providers.dart';
import '../features/queue/presentation/queue_badge.dart';
import '../features/team/presentation/user_button.dart';
import '../shared/l10n/gen/app_localizations.dart';
import 'router.dart';

/// Adaptive navigation. Phones: a floating frosted bar with a raised
/// gradient "+" in the middle. Wide screens (Windows, tablets): a rail with
/// the same create button on top.
class AppShell extends ConsumerWidget {
  const AppShell({super.key, required this.location, required this.child});
  final String location;
  final Widget child;

  static const _paths = [
    Routes.home,
    Routes.templates,
    Routes.data,
    Routes.printers,
    Routes.library,
    Routes.settings,
  ];

  int get _index {
    for (var i = _paths.length - 1; i > 0; i--) {
      if (location.startsWith(_paths[i])) return i;
    }
    return 0;
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l = AppLocalizations.of(context);
    // Windows: keep the print host alive (it restarts if the user left it on).
    if (ref.read(lanHostSupportedProvider)) ref.listen(lanHostControllerProvider, (_, _) {});
    final items = [
      (Icons.space_dashboard_outlined, Icons.space_dashboard_rounded, l.home),
      (Icons.auto_awesome_mosaic_outlined, Icons.auto_awesome_mosaic, l.templates),
      (Icons.table_chart_outlined, Icons.table_chart_rounded, l.data),
      (Icons.print_outlined, Icons.print_rounded, l.printers),
      (Icons.inventory_2_outlined, Icons.inventory_2_rounded, l.productLibrary),
      (Icons.tune_outlined, Icons.tune_rounded, l.settings),
    ];
    void go(int i) {
      tapHaptic();
      context.go(_paths[i]);
    }

    final wide = MediaQuery.sizeOf(context).width >= SlsBreakpoints.wide;
    if (wide) {
      return Scaffold(
        body: Row(
          children: [
            NavigationRail(
              selectedIndex: _index,
              onDestinationSelected: go,
              trailing: const Padding(
                padding: EdgeInsets.only(top: SlsSpace.lg),
                child: UserButton(),
              ),
              leading: Padding(
                padding: const EdgeInsets.symmetric(vertical: SlsSpace.lg),
                child: Column(
                  children: [
                    const BrandMark(size: 40),
                    const SizedBox(height: SlsSpace.lg),
                    CreateButton(onPressed: () => showCreateSheet(context, ref)),
                  ],
                ),
              ),
              destinations: [
                for (final (i, (o, s, t)) in items.indexed)
                  NavigationRailDestination(
                    icon: i == 3 ? QueueBadge(child: Icon(o)) : Icon(o),
                    selectedIcon: i == 3 ? QueueBadge(child: Icon(s)) : Icon(s),
                    label: Text(t),
                  ),
              ],
            ),
            const VerticalDivider(width: 1),
            Expanded(child: child),
          ],
        ),
      );
    }
    // Phone: settings lives in the Home header; the bar keeps 4 + create.
    final bar = items.sublist(0, 4);
    return Scaffold(
      extendBody: true,
      body: child,
      bottomNavigationBar: SafeArea(
        minimum: const EdgeInsets.fromLTRB(SlsSpace.lg, 0, SlsSpace.lg, SlsSpace.md),
        // Fixed-height bar: its labels grow to 130% at most (the screens
        // above follow the full 200%; ADR 0019).
        child: MediaQuery.withClampedTextScaling(
          maxScaleFactor: 1.3,
          child: SizedBox(
            height: 76,
            child: Stack(
              clipBehavior: Clip.none,
              alignment: Alignment.bottomCenter,
              children: [
                GlassSurface(
                  radius: SlsRadius.xl,
                  padding: const EdgeInsets.symmetric(horizontal: SlsSpace.xs),
                  child: SizedBox(
                    height: 64,
                    child: Row(
                      children: [
                        for (var i = 0; i < 2; i++)
                          _NavItem(item: bar[i], selected: _index == i, onTap: () => go(i)),
                        const SizedBox(width: 72),
                        for (var i = 2; i < 4; i++)
                          _NavItem(
                            item: bar[i],
                            selected: _index == i,
                            onTap: () => go(i),
                            queueBadge: i == 3,
                          ),
                      ],
                    ),
                  ),
                ),
                Positioned(
                  top: -10,
                  child: CreateButton(onPressed: () => showCreateSheet(context, ref), large: true),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _NavItem extends StatelessWidget {
  const _NavItem({
    required this.item,
    required this.selected,
    required this.onTap,
    this.queueBadge = false,
  });
  final (IconData, IconData, String) item;
  final bool selected;

  /// «الطابعات» shows the unfinished print-queue jobs.
  final bool queueBadge;
  final VoidCallback onTap;

  Widget _badge(Widget icon) => queueBadge ? QueueBadge(child: icon) : icon;

  @override
  Widget build(BuildContext context) {
    final c = Theme.of(context).colorScheme;
    final m = SlsMotion.of(context);
    return Expanded(
      child: Semantics(
        selected: selected,
        button: true,
        label: item.$3,
        child: InkResponse(
          onTap: onTap,
          radius: 36,
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              AnimatedContainer(
                duration: m.normal,
                curve: SlsCurves.standard,
                padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 4),
                decoration: BoxDecoration(
                  color: selected ? c.primary.withValues(alpha: 0.16) : Colors.transparent,
                  borderRadius: BorderRadius.circular(SlsRadius.pill),
                ),
                child: _badge(
                  Icon(
                    selected ? item.$2 : item.$1,
                    color: selected ? c.primary : c.onSurfaceVariant,
                    size: 22,
                  ),
                ),
              ),
              const SizedBox(height: 2),
              Text(
                item.$3,
                maxLines: 1,
                overflow: TextOverflow.fade,
                style: Theme.of(context).textTheme.labelSmall?.copyWith(
                  color: selected ? c.onSurface : c.onSurfaceVariant,
                  fontWeight: selected ? FontWeight.w700 : FontWeight.w500,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

/// The raised gradient "+" that opens the create sheet.
class CreateButton extends StatelessWidget {
  const CreateButton({super.key, required this.onPressed, this.large = false});
  final VoidCallback onPressed;
  final bool large;

  @override
  Widget build(BuildContext context) {
    final size = large ? 64.0 : 52.0;
    return PressableScale(
      key: const Key('create-fab'),
      semanticLabel: AppLocalizations.of(context).create,
      onTap: onPressed,
      child: AccentSurface(
        radius: size / 2.6,
        child: SizedBox(
          width: size,
          height: size,
          child: const Icon(Icons.add_rounded, size: 32, color: SlsColors.ink),
        ),
      ),
    );
  }
}
