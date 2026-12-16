import 'package:flutter/material.dart';
import 'package:sls_printing/sls_printing.dart';

import '../../../shared/l10n/gen/app_localizations.dart';

/// Label stock dropdown (built-in + the user's stocks, or custom) with
/// "save current size to my stocks" and, for a user stock, delete.
class StockPicker extends StatelessWidget {
  const StockPicker({
    super.key,
    required this.stocks,
    required this.selected,
    required this.onSelect,
    required this.onSave,
    required this.onDelete,
  });

  final List<LabelStockPreset> stocks;
  final LabelStockPreset? selected;
  final ValueChanged<LabelStockPreset?> onSelect;
  final VoidCallback onSave;
  final ValueChanged<String> onDelete;

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    final sel = selected;
    return Row(
      children: [
        Expanded(
          child: DropdownButtonFormField<String?>(
            key: ValueKey('stock-${sel?.id}-${stocks.length}'),
            initialValue: sel?.id,
            decoration: const InputDecoration(border: OutlineInputBorder()),
            items: [
              DropdownMenuItem(value: null, child: Text(l.customValue)),
              for (final x in stocks)
                DropdownMenuItem(
                  value: x.id,
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      if (x.user) const Icon(Icons.bookmark_rounded, size: 16),
                      Text(x.name),
                    ],
                  ),
                ),
            ],
            onChanged: (id) => onSelect(stocks.where((s) => s.id == id).firstOrNull),
          ),
        ),
        IconButton(
          key: const Key('save-stock'),
          tooltip: l.saveStock,
          onPressed: onSave,
          icon: const Icon(Icons.bookmark_add_outlined),
        ),
        if (sel != null && sel.user)
          IconButton(
            tooltip: l.deleteStock,
            onPressed: () => onDelete(sel.id),
            icon: const Icon(Icons.delete_outline),
          ),
      ],
    );
  }
}
