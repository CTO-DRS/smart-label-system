import 'package:flutter/material.dart';

import '../../../../designsystem/glass_surface.dart';
import '../../../../shared/l10n/gen/app_localizations.dart';
import '../../application/element_factory.dart';

/// Buttons that insert new elements.
class AddElementBar extends StatelessWidget {
  const AddElementBar({super.key, required this.onAdd, this.vertical = false});
  final void Function(NewElementKind kind) onAdd;
  final bool vertical;

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    final items = [
      (NewElementKind.text, Icons.title, l.addText),
      (NewElementKind.barcode, Icons.view_week_outlined, l.addBarcode),
      (NewElementKind.qr, Icons.qr_code_2, l.addQr),
      (NewElementKind.rect, Icons.crop_square, l.addRect),
      (NewElementKind.ellipse, Icons.circle_outlined, l.addEllipse),
      (NewElementKind.line, Icons.horizontal_rule, l.addLine),
    ];
    final buttons = [
      for (final (k, i, t) in items)
        IconButton(key: Key('add-${k.name}'), tooltip: t, icon: Icon(i), onPressed: () => onAdd(k)),
    ];
    return GlassSurface(
      padding: const EdgeInsets.all(4),
      child: vertical
          ? Column(mainAxisSize: MainAxisSize.min, children: buttons)
          : Row(mainAxisSize: MainAxisSize.min, children: buttons),
    );
  }
}
