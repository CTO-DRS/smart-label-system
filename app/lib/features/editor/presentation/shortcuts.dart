import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../application/editor_controller.dart';
import 'canvas/canvas_view_controller.dart';

/// Desktop keyboard shortcuts (Windows; also any hardware keyboard).
/// Ctrl+Z / Ctrl+Y (Ctrl+Shift+Z) undo/redo, Ctrl+C/V/D copy/paste/duplicate,
/// Ctrl+G / Ctrl+Shift+G group/ungroup, Ctrl+A select all, Delete remove,
/// arrows nudge 1 mm (Shift: 0.1 mm), Esc deselect, Ctrl +/-/0 zoom.
class EditorShortcuts extends StatelessWidget {
  const EditorShortcuts({
    super.key,
    required this.ctrl,
    required this.view,
    required this.focusNode,
    required this.child,
  });
  final EditorController ctrl;
  final CanvasViewController view;
  final FocusNode focusNode;
  final Widget child;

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
    final f = FocusManager.instance.primaryFocus;
    return f?.context?.widget is EditableText;
  }

  @override
  Widget build(BuildContext context) {
    VoidCallback g(VoidCallback f) => () {
      if (!_typing()) f();
    };
    return CallbackShortcuts(
      bindings: {
        const SingleActivator(LogicalKeyboardKey.keyZ, control: true): g(ctrl.undo),
        const SingleActivator(LogicalKeyboardKey.keyY, control: true): g(ctrl.redo),
        const SingleActivator(LogicalKeyboardKey.keyZ, control: true, shift: true): g(ctrl.redo),
        const SingleActivator(LogicalKeyboardKey.keyC, control: true): g(_copy),
        const SingleActivator(LogicalKeyboardKey.keyV, control: true): g(_paste),
        const SingleActivator(LogicalKeyboardKey.keyD, control: true): g(ctrl.duplicateSelection),
        const SingleActivator(LogicalKeyboardKey.keyG, control: true): g(ctrl.groupSelection),
        const SingleActivator(LogicalKeyboardKey.keyG, control: true, shift: true): g(
          ctrl.ungroupSelection,
        ),
        const SingleActivator(LogicalKeyboardKey.keyA, control: true): g(ctrl.selectAll),
        const SingleActivator(LogicalKeyboardKey.delete): g(ctrl.deleteSelection),
        const SingleActivator(LogicalKeyboardKey.backspace): g(ctrl.deleteSelection),
        const SingleActivator(LogicalKeyboardKey.escape): g(ctrl.clearSelection),
        const SingleActivator(LogicalKeyboardKey.arrowLeft): g(() => ctrl.nudge(-_mm, 0)),
        const SingleActivator(LogicalKeyboardKey.arrowRight): g(() => ctrl.nudge(_mm, 0)),
        const SingleActivator(LogicalKeyboardKey.arrowUp): g(() => ctrl.nudge(0, -_mm)),
        const SingleActivator(LogicalKeyboardKey.arrowDown): g(() => ctrl.nudge(0, _mm)),
        const SingleActivator(LogicalKeyboardKey.arrowLeft, shift: true): g(
          () => ctrl.nudge(-_fine, 0),
        ),
        const SingleActivator(LogicalKeyboardKey.arrowRight, shift: true): g(
          () => ctrl.nudge(_fine, 0),
        ),
        const SingleActivator(LogicalKeyboardKey.arrowUp, shift: true): g(
          () => ctrl.nudge(0, -_fine),
        ),
        const SingleActivator(LogicalKeyboardKey.arrowDown, shift: true): g(
          () => ctrl.nudge(0, _fine),
        ),
        const SingleActivator(LogicalKeyboardKey.equal, control: true): () => view.zoomBy(1.25),
        const SingleActivator(LogicalKeyboardKey.minus, control: true): () => view.zoomBy(0.8),
        const SingleActivator(LogicalKeyboardKey.digit0, control: true): view.fit,
      },
      child: Focus(focusNode: focusNode, autofocus: true, child: child),
    );
  }
}
