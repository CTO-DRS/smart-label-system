import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../designsystem/brand.dart';
import '../../../../designsystem/glass_surface.dart';
import '../../../../designsystem/tokens.dart';
import '../../../../shared/l10n/gen/app_localizations.dart';
import '../../application/editor_controller.dart';
import '../../application/element_factory.dart';
import '../canvas/canvas_view_controller.dart';
import '../image_insert.dart';

/// Floating frosted tool palette over the canvas: insert tools, then view
/// tools (zoom, grid, snap, rulers). Vertical on wide screens, a scrollable
/// row on phones.
class ToolPalette extends ConsumerWidget {
  const ToolPalette({
    super.key,
    required this.designId,
    required this.view,
    required this.showRulers,
    required this.onToggleRulers,
    this.vertical = false,
  });
  final String designId;
  final CanvasViewController view;
  final bool showRulers;
  final VoidCallback onToggleRulers;
  final bool vertical;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l = AppLocalizations.of(context);
    final s = ref.watch(editorControllerProvider(designId));
    final ctrl = ref.read(editorControllerProvider(designId).notifier);
    final c = Theme.of(context).colorScheme;
    final add = [
      (NewElementKind.text, Icons.title_rounded, l.addText),
      (NewElementKind.barcode, Icons.view_week_outlined, l.addBarcode),
      (NewElementKind.qr, Icons.qr_code_2_rounded, l.addQr),
      (NewElementKind.rect, Icons.crop_square_rounded, l.addRect),
      (NewElementKind.ellipse, Icons.circle_outlined, l.addEllipse),
      (NewElementKind.line, Icons.horizontal_rule_rounded, l.addLine),
    ];
    Widget tool(Key key, IconData icon, String tip, VoidCallback onTap, {bool on = false}) =>
        IconButton(
          key: key,
          tooltip: tip,
          isSelected: on,
          style: IconButton.styleFrom(
            foregroundColor: c.onSurface,
            backgroundColor: on ? c.primary.withValues(alpha: 0.16) : null,
          ),
          icon: Icon(icon, size: 22, color: on ? c.primary : null),
          onPressed: () {
            tapHaptic();
            onTap();
          },
        );
    final divider = vertical
        ? const SizedBox(width: 28, child: Divider(height: SlsSpace.md))
        : const SizedBox(height: 28, child: VerticalDivider(width: SlsSpace.md));
    final children = [
      for (final (k, i, t) in add)
        tool(Key('add-${k.name}'), i, t, () => ctrl.add(k, sampleText: l.newText)),
      tool(
        const Key('add-image'),
        Icons.add_photo_alternate_outlined,
        l.addImage,
        () => insertImageFlow(context, ref, designId),
      ),
      divider,
      tool(const Key('tool-zoom-out'), Icons.zoom_out_rounded, l.zoomOut, () => view.zoomBy(0.8)),
      tool(const Key('tool-zoom-fit'), Icons.fit_screen_rounded, l.zoomFit, view.fit),
      tool(const Key('tool-zoom-in'), Icons.zoom_in_rounded, l.zoomIn, () => view.zoomBy(1.25)),
      divider,
      tool(const Key('tool-grid'), Icons.grid_4x4_rounded, l.grid, ctrl.toggleGrid, on: s.showGrid),
      tool(
        const Key('tool-snap'),
        Icons.align_horizontal_center_rounded,
        l.snap,
        ctrl.toggleSnap,
        on: s.snap.guidesEnabled,
      ),
      tool(
        const Key('tool-rulers'),
        Icons.straighten_rounded,
        l.rulers,
        onToggleRulers,
        on: showRulers,
      ),
    ];
    return GlassSurface(
      key: const Key('tool-palette'),
      radius: SlsRadius.lg,
      padding: const EdgeInsets.all(SlsSpace.xs),
      child: vertical
          ? SingleChildScrollView(
              child: Column(mainAxisSize: MainAxisSize.min, children: children),
            )
          : SingleChildScrollView(
              scrollDirection: Axis.horizontal,
              child: Row(mainAxisSize: MainAxisSize.min, children: children),
            ),
    );
  }
}
