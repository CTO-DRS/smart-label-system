import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:sls_core/sls_core.dart';
import 'package:sls_layout/sls_layout.dart';

import '../../../../designsystem/tokens.dart';
import '../../../../shared/l10n/gen/app_localizations.dart';
import '../../../designs/design_service.dart';
import '../../application/editor_controller.dart';
import 'fields.dart';
import 'inspector_kinds.dart';
import 'layers_panel.dart';

/// Properties of the selection, or of the label itself when nothing is
/// selected.
class InspectorPanel extends ConsumerWidget {
  const InspectorPanel({super.key, required this.designId});
  final String designId;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l = AppLocalizations.of(context);
    final s = ref.watch(editorControllerProvider(designId));
    final ctrl = ref.read(editorControllerProvider(designId).notifier);
    final doc = s.document;
    if (doc == null) return const SizedBox.shrink();
    final sel = s.editor!.selectedElements;
    final List<Widget> body;
    if (sel.isEmpty) {
      body = _labelSettings(context, l, doc, ctrl);
    } else if (sel.length > 1) {
      body = [Text(l.multiSelection(sel.length))];
    } else {
      body = _element(context, l, doc, sel.single, ctrl);
    }
    return ListView(
      padding: const EdgeInsets.all(SlsSpace.md),
      children: [
        for (final w in body)
          Padding(
            padding: const EdgeInsets.only(bottom: SlsSpace.md),
            child: w,
          ),
      ],
    );
  }

  List<Widget> _labelSettings(
    BuildContext context,
    AppLocalizations l,
    LabelDocument doc,
    EditorController ctrl,
  ) => [
    Text(l.labelSettings, style: Theme.of(context).textTheme.titleSmall),
    CommitField(
      key: const Key('doc-name'),
      label: l.labelName,
      value: doc.name,
      onCommit: (v) {
        if (v.trim().isEmpty || v.length > Limits.maxNameLength) return l.invalidValue;
        ctrl.run(RenameDocument(v));
        return null;
      },
    ),
    FieldRow(
      MmField(
        label: l.widthMm,
        value: doc.canvas.width,
        min: Limits.minCanvas,
        max: DesignService.maxWidthHmm,
        invalidText: l.invalidSize,
        onChanged: (w) => ctrl.run(ResizeCanvas(w, doc.canvas.height)),
      ),
      MmField(
        label: l.heightMm,
        value: doc.canvas.height,
        min: Limits.minCanvas,
        max: Limits.maxCanvasHeight,
        invalidText: l.invalidSize,
        onChanged: (h) => ctrl.run(ResizeCanvas(doc.canvas.width, h)),
      ),
    ),
    Text(l.elementsCount(doc.elements.length), style: Theme.of(context).textTheme.bodySmall),
  ];

  List<Widget> _element(
    BuildContext context,
    AppLocalizations l,
    LabelDocument doc,
    LabelElement e,
    EditorController ctrl,
  ) {
    final f = e.frame;
    void setFrame(Frame nf) => ctrl.run(SetFrames({e.id: nf}));
    final locked = e.locked;
    final isLine = e is LineElement;
    return [
      Row(
        children: [
          Icon(iconFor(e.kind), size: 20),
          const SizedBox(width: SlsSpace.sm),
          Expanded(
            child: Text(
              describe(e, l),
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: Theme.of(context).textTheme.titleSmall,
            ),
          ),
          if (locked) Chip(avatar: const Icon(Icons.lock, size: 16), label: Text(l.lockedElement)),
        ],
      ),
      if (locked)
        OutlinedButton.icon(
          onPressed: () => ctrl.run(SetLocked({e.id}, locked: false)),
          icon: const Icon(Icons.lock_open),
          label: Text(l.unlock),
        )
      else ...[
        Text(l.positionSize, style: Theme.of(context).textTheme.labelLarge),
        FieldRow(
          MmField(
            label: 'X',
            value: f.x,
            invalidText: l.invalidValue,
            onChanged: (v) => setFrame(f.copyWith(x: v)),
          ),
          MmField(
            label: 'Y',
            value: f.y,
            invalidText: l.invalidValue,
            onChanged: (v) => setFrame(f.copyWith(y: v)),
          ),
        ),
        FieldRow(
          MmField(
            label: l.widthMm,
            value: f.width,
            min: isLine ? 0 : 1,
            invalidText: l.invalidValue,
            onChanged: (v) => setFrame(f.copyWith(width: v)),
          ),
          MmField(
            label: l.heightMm,
            value: f.height,
            min: isLine ? 0 : 1,
            invalidText: l.invalidValue,
            onChanged: (v) => setFrame(f.copyWith(height: v)),
          ),
        ),
        CommitField(
          label: l.rotation,
          value: f.rotation.toStringAsFixed(f.rotation == f.rotation.roundToDouble() ? 0 : 1),
          keyboardType: const TextInputType.numberWithOptions(decimal: true, signed: true),
          onCommit: (t) {
            final v = double.tryParse(normalizeDigits(t).replaceAll('٫', '.'));
            if (v == null || !v.isFinite) return l.invalidValue;
            ctrl.run(RotateElements({e.id}, v));
            return null;
          },
        ),
        const Divider(),
        ...kindFields(context, l, doc, e, ctrl),
      ],
    ];
  }
}
