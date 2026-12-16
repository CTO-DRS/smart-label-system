import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import '../designsystem/tokens.dart';
import '../shared/l10n/gen/app_localizations.dart';
import 'router.dart';

/// Adaptive navigation: a rail on wide screens (Windows/tablets), a bottom
/// bar on phones.
class AppShell extends StatelessWidget {
  const AppShell({super.key, required this.location, required this.child});
  final String location;
  final Widget child;

  static const _paths = [Routes.home, Routes.templates, Routes.printers, Routes.settings];

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    final index = location.startsWith(Routes.printers)
        ? 2
        : _paths.indexOf(location).clamp(0, _paths.length - 1);
    void go(int i) => context.go(_paths[i]);
    final items = [
      (Icons.space_dashboard_outlined, Icons.space_dashboard, l.home),
      (Icons.grid_view_outlined, Icons.grid_view, l.templates),
      (Icons.print_outlined, Icons.print, l.printers),
      (Icons.settings_outlined, Icons.settings, l.settings),
    ];
    final wide = MediaQuery.sizeOf(context).width >= SlsBreakpoints.wide;
    if (wide) {
      return Scaffold(
        body: Row(
          children: [
            NavigationRail(
              selectedIndex: index,
              onDestinationSelected: go,
              labelType: NavigationRailLabelType.all,
              leading: const Padding(
                padding: EdgeInsets.symmetric(vertical: SlsSpace.lg),
                child: Icon(Icons.local_offer, color: SlsColors.seed, size: 32),
              ),
              destinations: [
                for (final (o, s, t) in items)
                  NavigationRailDestination(icon: Icon(o), selectedIcon: Icon(s), label: Text(t)),
              ],
            ),
            const VerticalDivider(width: 1),
            Expanded(child: child),
          ],
        ),
      );
    }
    return Scaffold(
      body: child,
      bottomNavigationBar: NavigationBar(
        selectedIndex: index,
        onDestinationSelected: go,
        destinations: [
          for (final (o, s, t) in items)
            NavigationDestination(icon: Icon(o), selectedIcon: Icon(s), label: t),
        ],
      ),
    );
  }
}
