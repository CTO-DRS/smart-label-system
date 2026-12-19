import 'package:flutter/material.dart';
import 'package:sls_core/sls_core.dart';

import '../../../../shared/l10n/gen/app_localizations.dart';
import 'view_transform.dart';

/// Screen-reader view of the painted label (ADR 0019): one node per visible
/// element at its on-screen rectangle, with an Arabic name ("نص: حليب"),
/// its selected state and a tap action that selects it. Draws nothing and
/// takes no pointer events, so mouse/touch editing is unchanged.
class CanvasSemantics extends StatelessWidget {
  const CanvasSemantics({
    super.key,
    required this.document,
    required this.view,
    required this.selectedIds,
    required this.onSelect,
  });

  final LabelDocument document;
  final ViewTransform view;
  final Set<String> selectedIds;
  final ValueChanged<String> onSelect;

  static String kindName(AppLocalizations l, ElementKind k) => switch (k) {
    ElementKind.text => l.semElemText,
    ElementKind.barcode => l.semElemBarcode,
    ElementKind.qr => l.semElemQr,
    ElementKind.image => l.semElemImage,
    ElementKind.rect || ElementKind.ellipse => l.semElemShape,
    ElementKind.line => l.semElemLine,
  };

  /// What a screen reader says for [e].
  static String describe(AppLocalizations l, LabelElement e) {
    final content = switch (e) {
      TextElement(:final text) => text,
      BarcodeElement(:final data) => data,
      QrElement(:final data) => data,
      _ => e.name ?? '',
    };
    final short = content.length > 60 ? '${content.substring(0, 60)}…' : content;
    final kind = kindName(l, e.kind);
    return short.trim().isEmpty ? kind : l.semElement(kind, short);
  }

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    final visible = [
      for (final e in document.paintOrder)
        if (e.visible) e,
    ];
    return IgnorePointer(
      child: Semantics(
        key: const Key('canvas-semantics'),
        container: true,
        explicitChildNodes: true,
        label: l.semCanvas('${visible.length}'),
        child: Stack(
          children: [
            for (final e in visible.reversed)
              Positioned.fromRect(
                rect: Rect.fromLTWH(
                  view.origin.dx + view.len(e.frame.x),
                  view.origin.dy + view.len(e.frame.y),
                  view.len(e.frame.width).clamp(1, double.infinity),
                  view.len(e.frame.height).clamp(1, double.infinity),
                ),
                child: Semantics(
                  container: true,
                  button: true,
                  selected: selectedIds.contains(e.id),
                  label: describe(l, e),
                  onTap: () => onSelect(e.id),
                  child: const SizedBox.expand(),
                ),
              ),
          ],
        ),
      ),
    );
  }
}
