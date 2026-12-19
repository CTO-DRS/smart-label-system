import 'dart:io';

import 'package:desktop_drop/desktop_drop.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../features/files/file_open_service.dart';
import '../features/home/application/print_last.dart';
import '../features/home/presentation/home_actions.dart';
import '../features/palette/command_palette.dart';
import '../shared/l10n/gen/app_localizations.dart';

/// App-wide keys (Ctrl+K palette, Ctrl+N new, Ctrl+O open, Ctrl+P print
/// last) and, on Windows, drag-and-drop of files onto the window. The keys
/// are read from [HardwareKeyboard] so they work whatever has focus; Ctrl+P
/// is left to the editor while it is open (it prints the open design).
class GlobalShortcuts extends ConsumerStatefulWidget {
  const GlobalShortcuts({super.key, required this.router, required this.child, this.dropEnabled});
  final GoRouter router;
  final Widget child;

  /// Defaults to Windows only.
  final bool? dropEnabled;

  @override
  ConsumerState<GlobalShortcuts> createState() => _GlobalShortcutsState();
}

class _GlobalShortcutsState extends ConsumerState<GlobalShortcuts> {
  bool _dragging = false;
  bool _busy = false;

  BuildContext? get _nav => widget.router.routerDelegate.navigatorKey.currentContext;
  String get _location => widget.router.routerDelegate.currentConfiguration.uri.path;

  Future<void> _run(Future<void> Function(BuildContext nav) f) async {
    final nav = _nav;
    if (nav == null || _busy) return;
    _busy = true;
    try {
      await f(nav);
    } finally {
      _busy = false;
    }
  }

  late final Map<ShortcutActivator, Future<void> Function(BuildContext)> _keys = {
    const SingleActivator(LogicalKeyboardKey.keyK, control: true): (c) =>
        showCommandPalette(c, ref, location: _location),
    const SingleActivator(LogicalKeyboardKey.keyN, control: true): (c) =>
        HomeActions(c, ref).newBlank(),
    const SingleActivator(LogicalKeyboardKey.keyO, control: true): (c) =>
        FileOpener(c, ref, location: _location).pickAndOpen(),
    const SingleActivator(LogicalKeyboardKey.keyP, control: true): (c) => printLastLabel(c, ref),
  };

  @override
  void initState() {
    super.initState();
    HardwareKeyboard.instance.addHandler(_onKey);
  }

  @override
  void dispose() {
    HardwareKeyboard.instance.removeHandler(_onKey);
    super.dispose();
  }

  bool _onKey(KeyEvent e) {
    if (e is! KeyDownEvent) return false;
    final editor = _location.startsWith('/editor/');
    for (final k in _keys.entries) {
      if (!k.key.accepts(e, HardwareKeyboard.instance)) continue;
      if (editor && e.logicalKey == LogicalKeyboardKey.keyP) return false;
      _run(k.value);
      return true;
    }
    return false;
  }

  Future<void> _dropped(DropDoneDetails d) async {
    setState(() => _dragging = false);
    for (final f in d.files) {
      await _run(
        (c) async => FileOpener(
          c,
          ref,
          location: _location,
        ).openBytes(f.name, await f.readAsBytes(), path: f.path.isEmpty ? null : f.path),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final keys = widget.child;
    if (!(widget.dropEnabled ?? (Platform.isWindows || Platform.isMacOS))) return keys;
    return DropTarget(
      onDragEntered: (_) => setState(() => _dragging = true),
      onDragExited: (_) => setState(() => _dragging = false),
      onDragDone: _dropped,
      child: Stack(
        children: [
          keys,
          if (_dragging) const Positioned.fill(child: IgnorePointer(child: _DropHint())),
        ],
      ),
    );
  }
}

class _DropHint extends StatelessWidget {
  const _DropHint();
  @override
  Widget build(BuildContext context) {
    final c = Theme.of(context).colorScheme;
    return ColoredBox(
      color: c.primary.withValues(alpha: 0.12),
      child: Center(
        child: Material(
          color: c.surface,
          borderRadius: BorderRadius.circular(16),
          child: Padding(
            padding: const EdgeInsets.all(24),
            child: Text(
              AppLocalizations.of(context).dropHere,
              style: Theme.of(context).textTheme.titleLarge,
            ),
          ),
        ),
      ),
    );
  }
}
