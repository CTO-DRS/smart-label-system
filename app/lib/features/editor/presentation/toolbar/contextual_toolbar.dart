import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:sls_core/sls_core.dart';
import 'package:sls_layout/sls_layout.dart';

import '../../../../designsystem/glass_surface.dart';
import '../../../../shared/l10n/gen/app_localizations.dart';
import '../../application/editor_controller.dart';
import '../canvas/inline_text_editor.dart';

/// Floating toolbar shown while something is selected.
class ContextualToolbar extends ConsumerWidget {
  const ContextualToolbar({super.key, required this.designId});
  final String designId;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l = AppLocalizations.of(context);
    final s = ref.watch(editorControllerProvider(designId));
    final ctrl = ref.read(editorControllerProvider(designId).notifier);
    final sel = s.editor?.selectedElements ?? const [];
    if (sel.isEmpty) return const SizedBox.shrink();
    final ids = s.selection;
    final anyLocked = sel.any((e) => e.locked);
    final grouped = sel.any((e) => e.groupId != null);
    Widget b(IconData i, String tip, VoidCallback? f) => IconButton(
      icon: Icon(i, size: 20),
      tooltip: tip,
      onPressed: f,
      visualDensity: VisualDensity.compact,
    );
    void align(AlignMode m) => ctrl.run(AlignElements(ids, m));
    return GlassSurface(
      padding: const EdgeInsets.symmetric(horizontal: 4, vertical: 2),
      child: SingleChildScrollView(
        scrollDirection: Axis.horizontal,
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            if (sel.length == 1 && sel.single is TextElement && !anyLocked) ...[
              IconButton(
                key: const Key('edit-text-inline'),
                icon: const Icon(Icons.edit_note_rounded, size: 20),
                tooltip: l.editText,
                visualDensity: VisualDensity.compact,
                onPressed: () =>
                    ref.read(inlineEditProvider(designId).notifier).start(sel.single.id),
              ),
              const SizedBox(height: 24, child: VerticalDivider()),
            ],
            b(Icons.align_horizontal_left, l.alignLeft, () => align(AlignMode.left)),
            b(Icons.align_horizontal_center, l.alignCenterH, () => align(AlignMode.centerH)),
            b(Icons.align_horizontal_right, l.alignRight, () => align(AlignMode.right)),
            b(Icons.align_vertical_top, l.alignTop, () => align(AlignMode.top)),
            b(Icons.align_vertical_center, l.alignCenterV, () => align(AlignMode.centerV)),
            b(Icons.align_vertical_bottom, l.alignBottom, () => align(AlignMode.bottom)),
            if (sel.length >= 3) ...[
              b(
                Icons.horizontal_distribute,
                l.distributeH,
                () => ctrl.run(DistributeElements(ids, DistributeAxis.horizontal)),
              ),
              b(
                Icons.vertical_distribute,
                l.distributeV,
                () => ctrl.run(DistributeElements(ids, DistributeAxis.vertical)),
              ),
            ],
            const SizedBox(height: 24, child: VerticalDivider()),
            b(
              Icons.flip_to_front,
              l.bringToFront,
              () => ctrl.run(ReorderElements(ids, ZOrderOp.bringToFront)),
            ),
            b(
              Icons.arrow_upward,
              l.bringForward,
              () => ctrl.run(ReorderElements(ids, ZOrderOp.bringForward)),
            ),
            b(
              Icons.arrow_downward,
              l.sendBackward,
              () => ctrl.run(ReorderElements(ids, ZOrderOp.sendBackward)),
            ),
            b(
              Icons.flip_to_back,
              l.sendToBack,
              () => ctrl.run(ReorderElements(ids, ZOrderOp.sendToBack)),
            ),
            const SizedBox(height: 24, child: VerticalDivider()),
            if (sel.length >= 2 && !grouped)
              b(Icons.workspaces_outline, l.group, ctrl.groupSelection),
            if (grouped) b(Icons.workspaces_filled, l.ungroup, ctrl.ungroupSelection),
            b(
              anyLocked ? Icons.lock_open : Icons.lock_outline,
              anyLocked ? l.unlock : l.lock,
              () => ctrl.run(SetLocked(ids, locked: !anyLocked)),
            ),
            b(Icons.copy_all_outlined, l.duplicate, ctrl.duplicateSelection),
            b(
              Icons.delete_outline,
              l.delete,
              anyLocked && sel.every((e) => e.locked) ? null : ctrl.deleteSelection,
            ),
          ],
        ),
      ),
    );
  }
}
