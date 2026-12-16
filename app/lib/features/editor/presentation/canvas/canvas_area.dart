import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../designsystem/label_preview.dart';
import '../../../../designsystem/tokens.dart';
import '../../application/editor_controller.dart';
import '../toolbar/contextual_toolbar.dart';
import '../toolbar/tool_palette.dart';
import 'canvas_view_controller.dart';
import 'editor_canvas.dart';
import 'mm_rulers.dart';

/// The canvas with its overlays: mm rulers, the contextual toolbar on top
/// and the floating tool palette (start edge on wide screens, bottom on
/// phones). The canvas is a Hero so a design thumbnail flies into it.
/// Width (wide) or height (phone) kept free for the tool palette.
const double paletteRoom = 72;

class CanvasArea extends ConsumerWidget {
  const CanvasArea({
    super.key,
    required this.designId,
    required this.view,
    required this.wide,
    required this.showRulers,
    required this.onToggleRulers,
  });
  final String designId;
  final CanvasViewController view;
  final bool wide, showRulers;
  final VoidCallback onToggleRulers;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final s = ref.watch(editorControllerProvider(designId));
    final doc = s.document;
    if (doc == null) return const SizedBox.shrink();
    final inset = showRulers ? MmRulers.thickness : 0.0;
    final palette = ToolPalette(
      designId: designId,
      view: view,
      vertical: wide,
      showRulers: showRulers,
      onToggleRulers: onToggleRulers,
    );
    return Stack(
      children: [
        Positioned.fill(
          child: ColoredBox(color: Theme.of(context).colorScheme.surfaceContainerLowest),
        ),
        // The canvas and its rulers leave room for the floating palette so
        // the fitted label is never hidden under it.
        Positioned.fill(
          child: Padding(
            padding: wide
                ? const EdgeInsetsDirectional.only(start: paletteRoom)
                : const EdgeInsets.only(bottom: paletteRoom),
            child: Stack(
              children: [
                Positioned.fill(
                  child: Hero(
                    tag: 'design-$designId',
                    flightShuttleBuilder: (_, _, _, _, _) => Material(
                      type: MaterialType.transparency,
                      child: LabelPreview(document: doc),
                    ),
                    child: EditorCanvas(designId: designId, view: view),
                  ),
                ),
                if (showRulers)
                  Positioned.fill(
                    child: MmRulers(
                      view: view,
                      canvasWidth: doc.canvas.width,
                      canvasHeight: doc.canvas.height,
                      selection: s.editor?.selectionBounds,
                    ),
                  ),
              ],
            ),
          ),
        ),
        Positioned(
          top: SlsSpace.md + inset,
          left: 0,
          right: 0,
          child: Center(child: ContextualToolbar(designId: designId)),
        ),
        if (wide)
          PositionedDirectional(
            start: SlsSpace.sm,
            top: 0,
            bottom: 0,
            child: Center(child: palette),
          )
        else
          Positioned(
            bottom: SlsSpace.md,
            left: SlsSpace.md,
            right: SlsSpace.md,
            child: Center(child: palette),
          ),
      ],
    );
  }
}
