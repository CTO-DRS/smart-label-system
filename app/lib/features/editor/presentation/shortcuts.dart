import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../application/editor_controller.dart';
import 'canvas/canvas_view_controller.dart';

/// Desktop keyboard shortcuts (Windows; also any hardware keyboard).
/// Ctrl+Z / Ctrl+Y (Ctrl+Shift+Z) undo/redo, Ctrl+C/V/D copy/paste/duplicate,
/// Ctrl+G / Ctrl+Shift+G group/ungroup, Ctrl+A select all, Delete remove,
/// arrows nudge 1 mm (Shift: 0.1 mm), Esc deselect, Ctrl +/-/0 zoom,
/// Enter / F2 edit the selected text in place. While a text field has focus
/// no shortcut fires and every key reaches the field.
class EditorShortcuts extends StatelessWidget {
  const EditorShortcuts({
    super.key,
    required this.ctrl,
    required this.view,
    required this.focusNode,
    required this.child,
    this.onEditText,
  });
  final EditorController ctrl;
  final CanvasViewController view;
  final FocusNode focusNode;
  final Widget child;
  final VoidCallback? onEditText;

  static const _mm = 100;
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
      const SingleActivator(LogicalKeyboardKey.arrowLeft): () => ctrl.nudge(-_mm, 0),
      const SingleActivator(LogicalKeyboardKey.arrowRight): () => ctrl.nudge(_mm, 0),
      const SingleActivator(LogicalKeyboardKey.arrowUp): () => ctrl.nudge(0, -_mm),
      const SingleActivator(LogicalKeyboardKey.arrowDown): () => ctrl.nudge(0, _mm),
      const SingleActivator(LogicalKeyboardKey.arrowLeft, shift: true): () => ctrl.nudge(-_fine, 0),
      const SingleActivator(LogicalKeyboardKey.arrowRight, shift: true): () => ctrl.nudge(_fine, 0),
      const SingleActivator(LogicalKeyboardKey.arrowUp, shift: true): () => ctrl.nudge(0, -_fine),
      const SingleActivator(LogicalKeyboardKey.arrowDown, shift: true): () => ctrl.nudge(0, _fine),
      const SingleActivator(LogicalKeyboardKey.equal, control: true): () => view.zoomBy(1.25),
      const SingleActivator(LogicalKeyboardKey.minus, control: true): () => view.zoomBy(0.8),
      const SingleActivator(LogicalKeyboardKey.digit0, control: true): view.fit,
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
