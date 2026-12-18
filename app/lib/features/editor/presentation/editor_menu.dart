import 'package:flutter/material.dart';

import '../../../shared/l10n/gen/app_localizations.dart';

enum EditorMenuItem { fill, batch, thermal, size, export }

/// The editor's overflow menu: fill from a product, batch print,
/// «معاينة حرارية», «مقاس أنسب» and export.
class EditorMenu extends StatelessWidget {
  const EditorMenu({super.key, required this.onSelected});
  final void Function(EditorMenuItem) onSelected;

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    String label(EditorMenuItem i) => switch (i) {
      EditorMenuItem.fill => l.fillFromProduct,
      EditorMenuItem.batch => l.batchPrint,
      EditorMenuItem.thermal => l.thermalPreview,
      EditorMenuItem.size => l.sizeSuggestTitle,
      EditorMenuItem.export => l.exportSlabel,
    };
    return PopupMenuButton<EditorMenuItem>(
      key: const Key('editor-menu'),
      onSelected: onSelected,
      itemBuilder: (_) => [
        for (final i in EditorMenuItem.values)
          PopupMenuItem(key: Key('menu-${i.name}'), value: i, child: Text(label(i))),
      ],
    );
  }
}
