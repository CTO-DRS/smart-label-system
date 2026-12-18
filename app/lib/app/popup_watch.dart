import 'package:flutter/widgets.dart';

/// Counts popup routes (bottom sheets, dialogs, menus) open on any watched
/// navigator. Overlays drawn above the router, such as the coach card, use
/// it to step aside while a sheet or dialog is open.
class PopupWatch extends ChangeNotifier {
  final Set<Route<dynamic>> _open = {};

  /// True while at least one popup route is open.
  bool get isOpen => _open.isNotEmpty;

  /// A fresh observer for one navigator (a navigator takes its own instance).
  NavigatorObserver observer() => _PopupObserver(this);

  void _add(Route<dynamic>? r) {
    if (r is PopupRoute && _open.add(r)) _changed();
  }

  void _remove(Route<dynamic>? r) {
    if (r != null && _open.remove(r)) _changed();
  }

  void _changed() {
    // Navigator callbacks can arrive mid-build; listeners rebuild next frame.
    WidgetsBinding.instance.addPostFrameCallback((_) => notifyListeners());
    WidgetsBinding.instance.ensureVisualUpdate();
  }
}

class _PopupObserver extends NavigatorObserver {
  _PopupObserver(this.watch);
  final PopupWatch watch;

  @override
  void didPush(Route<dynamic> route, Route<dynamic>? previousRoute) => watch._add(route);

  @override
  void didPop(Route<dynamic> route, Route<dynamic>? previousRoute) => watch._remove(route);

  @override
  void didRemove(Route<dynamic> route, Route<dynamic>? previousRoute) => watch._remove(route);

  @override
  void didReplace({Route<dynamic>? newRoute, Route<dynamic>? oldRoute}) {
    watch._remove(oldRoute);
    watch._add(newRoute);
  }
}
