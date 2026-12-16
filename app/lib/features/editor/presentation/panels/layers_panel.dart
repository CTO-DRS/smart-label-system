import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:sls_core/sls_core.dart';
import 'package:sls_layout/sls_layout.dart';

import '../../../../designsystem/tokens.dart';
import '../../../../shared/l10n/gen/app_localizations.dart';
import '../../application/editor_controller.dart';

IconData iconFor(ElementKind k) => switch (k) {
  ElementKind.text => Icons.title,
  ElementKind.image => Icons.image_outlined,
  ElementKind.barcode => Icons.view_week_outlined,
  ElementKind.qr => Icons.qr_code_2,
  ElementKind.rect => Icons.crop_square,
  ElementKind.ellipse => Icons.circle_outlined,
  ElementKind.line => Icons.horizontal_rule,
};

String describe(LabelElement e, AppLocalizations l) {
  if (e.name != null && e.name!.isNotEmpty) return e.name!;
  return switch (e) {
    TextElement(:final text) => text.isEmpty ? l.addText : text,
    BarcodeElement(:final data) => '${l.addBarcode} · $data',
    QrElement() => l.addQr,
    RectElement() => l.addRect,
    EllipseElement() => l.addEllipse,
    LineElement() => l.addLine,
    ImageElement() => 'Image',
  };
}

/// Elements top-most first, with lock/visibility toggles. Drag the handle
/// to change the stacking order (one undo step per drop).
class LayersPanel extends ConsumerWidget {
  const LayersPanel({super.key, required this.designId});
  final String designId;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l = AppLocalizations.of(context);
    final s = ref.watch(editorControllerProvider(designId));
    final ctrl = ref.read(editorControllerProvider(designId).notifier);
    final doc = s.document;
    if (doc == null) return const SizedBox.shrink();
    final items = doc.paintOrder.reversed.toList();
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Padding(
          padding: const EdgeInsets.all(SlsSpace.md),
          child: Text(l.layers, style: Theme.of(context).textTheme.titleSmall),
        ),
        Expanded(
          child: ReorderableListView.builder(
            buildDefaultDragHandles: false,
            itemCount: items.length,
            onReorderItem: (from, to) =>
                ctrl.run(MoveInPaintOrder(items[from].id, items.length - 1 - to)),
            itemBuilder: (context, i) {
              final e = items[i];
              final selected = s.selection.contains(e.id);
              return ListTile(
                key: ValueKey('layer-${e.id}'),
                dense: true,
                selected: selected,
                leading: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    ReorderableDragStartListener(
                      index: i,
                      child: Tooltip(
                        message: l.dragToReorder,
                        child: Icon(
                          Icons.drag_indicator_rounded,
                          key: ValueKey('drag-handle-${e.id}'),
                          size: 18,
                        ),
                      ),
                    ),
                    const SizedBox(width: 4),
                    Icon(iconFor(e.kind), size: 20),
                  ],
                ),
                title: Text(describe(e, l), maxLines: 1, overflow: TextOverflow.ellipsis),
                subtitle: e.groupId == null
                    ? null
                    : Text(l.group, style: const TextStyle(fontSize: 11)),
                onTap: () => ctrl.select([e.id]),
                trailing: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    IconButton(
                      tooltip: e.visible ? l.visible : l.visible,
                      iconSize: 18,
                      icon: Icon(
                        e.visible ? Icons.visibility_outlined : Icons.visibility_off_outlined,
                      ),
                      onPressed: () =>
                          ctrl.run(UpdateElements([e.withCommon(visible: !e.visible)])),
                    ),
                    IconButton(
                      tooltip: e.locked ? l.unlock : l.lock,
                      iconSize: 18,
                      icon: Icon(e.locked ? Icons.lock : Icons.lock_open_outlined),
                      onPressed: () => ctrl.run(SetLocked({e.id}, locked: !e.locked)),
                    ),
                  ],
                ),
              );
            },
          ),
        ),
      ],
    );
  }
}
