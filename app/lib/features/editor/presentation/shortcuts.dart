import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../application/editor_controller.dart';
import 'canvas/canvas_view_controller.dart';

/// Desktop keyboard shortcuts (Windows; also any hardware keyboard).
/// Ctrl+Z / Ctrl+Y (Ctrl+Shift+Z) undo/redo, Ctrl+C/V/D copy/paste/duplicate,
/// Ctrl+G / Ctrl+Shift+G group/ungroup, Ctrl+A select all, Delete remove,
/// arrows nudge 1 mm (Shift: 10 mm, Alt: 0.1 mm), Esc deselect, Ctrl +/-/0
/// zoom, Ctrl+S save now, Ctrl+P print, Enter / F2 edit the selected text in
/// place. Ctrl+K/N/O are global (see `GlobalShortcuts`). While a text field has focus
/// no shortcut fires and every key reaches the field.
class EditorShortcuts extends StatelessWidget {
  const EditorShortcuts({
    super.key,
    required this.ctrl,
    required this.view,
    required this.focusNode,
    required this.child,
    this.onEditText,
    this.onSave,
    this.onPrint,
  });
  final EditorController ctrl;
  final CanvasViewController view;
  final FocusNode focusNode;
  final Widget child;
  final VoidCallback? onEditText;
  final VoidCallback? onSave;
  final VoidCallback? onPrint;

  static const _mm = 100;
  static const _big = 1000;
  static const _fine = 10;

  Future<void> _copy() async {
    final t = ctrl.copySelection();
    if (t != null) await Clipboard.setData(ClipboardData(text: t));
  }

  Future<void> _paste() async {
    final d = await Clipboard.getData(Clipboard.kTextPlain);
    if (d?.text != null) ctrl.paste(d!.text!);
  }

  bool _typing() {
    final ctx = FocusManager.instance.primaryFocus?.context;
    if (ctx == null) return false;
    return ctx.widget is EditableText || ctx.findAncestorStateOfType<EditableTextState>() != null;
  }

  @override
  Widget build(BuildContext context) {
    final bindings = <ShortcutActivator, VoidCallback>{
      const SingleActivator(LogicalKeyboardKey.keyZ, control: true): ctrl.undo,
      const SingleActivator(LogicalKeyboardKey.keyY, control: true): ctrl.redo,
      const SingleActivator(LogicalKeyboardKey.keyZ, control: true, shift: true): ctrl.redo,
      const SingleActivator(LogicalKeyboardKey.keyC, control: true): _copy,
      const SingleActivator(LogicalKeyboardKey.keyV, control: true): _paste,
      const SingleActivator(LogicalKeyboardKey.keyD, control: true): ctrl.duplicateSelection,
      const SingleActivator(LogicalKeyboardKey.keyG, control: true): ctrl.groupSelection,
      const SingleActivator(LogicalKeyboardKey.keyG, control: true, shift: true):
          ctrl.ungroupSelection,
      const SingleActivator(LogicalKeyboardKey.keyA, control: true): ctrl.selectAll,
      const SingleActivator(LogicalKeyboardKey.delete): ctrl.deleteSelection,
      const SingleActivator(LogicalKeyboardKey.backspace): ctrl.deleteSelection,
      const SingleActivator(LogicalKeyboardKey.escape): ctrl.clearSelection,
      for (final (step, shift, alt) in const [
        (_mm, false, false),
        (_big, true, false),
        (_fine, false, true),
      ]) ...{
        SingleActivator(LogicalKeyboardKey.arrowLeft, shift: shift, alt: alt): () =>
            ctrl.nudge(-step, 0),
        SingleActivator(LogicalKeyboardKey.arrowRight, shift: shift, alt: alt): () =>
            ctrl.nudge(step, 0),
        SingleActivator(LogicalKeyboardKey.arrowUp, shift: shift, alt: alt): () =>
            ctrl.nudge(0, -step),
        SingleActivator(LogicalKeyboardKey.arrowDown, shift: shift, alt: alt): () =>
            ctrl.nudge(0, step),
      },
      const SingleActivator(LogicalKeyboardKey.equal, control: true): () => view.zoomBy(1.25),
      const SingleActivator(LogicalKeyboardKey.minus, control: true): () => view.zoomBy(0.8),
      const SingleActivator(LogicalKeyboardKey.digit0, control: true): view.fit,
      const SingleActivator(LogicalKeyboardKey.keyS, control: true): ?onSave,
      const SingleActivator(LogicalKeyboardKey.keyP, control: true): ?onPrint,
      if (onEditText != null) ...{
        const SingleActivator(LogicalKeyboardKey.enter): onEditText!,
        const SingleActivator(LogicalKeyboardKey.f2): onEditText!,
      },
    };
    return Focus(
      canRequestFocus: false,
      skipTraversal: true,
      onKeyEvent: (node, event) {
        if (event is KeyUpEvent || _typing()) return KeyEventResult.ignored;
        for (final b in bindings.entries) {
          if (b.key.accepts(event, HardwareKeyboard.instance)) {
            b.value();
            return KeyEventResult.handled;
          }
        }
        return KeyEventResult.ignored;
      },
      child: Focus(focusNode: focusNode, autofocus: true, child: child),
    );
  }
}
