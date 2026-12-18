import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:sls_import/sls_import.dart';

import '../../designsystem/tokens.dart';
import '../../shared/l10n/gen/app_localizations.dart';
import '../library/presentation/product_picker.dart';
import 'expiry_providers.dart';

/// Parses `yyyy-mm-dd` (Western or Arabic-Indic digits) to a local date.
DateTime? parseExpiryDate(String s) {
  final t = s.trim().replaceAllMapped(RegExp('[٠-٩]'), (m) => '${m[0]!.codeUnitAt(0) - 0x0660}');
  final m = RegExp(r'^(\d{4})-(\d{1,2})-(\d{1,2})$').firstMatch(t);
  if (m == null) return null;
  final y = int.parse(m[1]!), mo = int.parse(m[2]!), d = int.parse(m[3]!);
  final dt = DateTime(y, mo, d);
  return dt.month == mo && dt.day == d ? dt : null;
}

/// «إضافة دفعة»: product (from the library), expiry date, batch number and
/// quantity. Returns the new batch id.
Future<String?> showBatchDialog(BuildContext context, WidgetRef ref, {ProductRecord? product}) =>
    showDialog<String>(
      context: context,
      builder: (_) => _BatchDialog(product: product),
    );

class _BatchDialog extends ConsumerStatefulWidget {
  const _BatchDialog({this.product});
  final ProductRecord? product;
  @override
  ConsumerState<_BatchDialog> createState() => _BatchDialogState();
}

class _BatchDialogState extends ConsumerState<_BatchDialog> {
  late ProductRecord? _product = widget.product;
  final _date = TextEditingController(), _batch = TextEditingController();
  final _qty = TextEditingController();
  String? _error;

  @override
  void dispose() {
    _date.dispose();
    _batch.dispose();
    _qty.dispose();
    super.dispose();
  }

  Future<void> _pickDate() async {
    final now = DateTime.now();
    final d = await showDatePicker(
      context: context,
      firstDate: DateTime(now.year - 5),
      lastDate: DateTime(now.year + 15),
      initialDate: parseExpiryDate(_date.text) ?? now,
    );
    if (d != null) setState(() => _date.text = expiryDate(d));
  }

  Future<void> _save() async {
    final l = AppLocalizations.of(context);
    final d = parseExpiryDate(_date.text);
    final q = _qty.text.trim().isEmpty ? null : int.tryParse(_qty.text.trim());
    final err = _product == null
        ? l.expiryNeedProduct
        : d == null
        ? l.expiryBadDate
        : _qty.text.trim().isNotEmpty && (q == null || q < 0)
        ? l.invalidValue
        : null;
    if (err != null) return setState(() => _error = err);
    final id = await ref
        .read(expiryRepositoryProvider)
        .add(productId: _product!.id, expiry: d!, batchNo: _batch.text, quantity: q);
    if (mounted) Navigator.pop(context, id);
  }

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    return AlertDialog(
      title: Text(l.expiryAddBatch),
      content: SizedBox(
        width: 380,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            OutlinedButton.icon(
              key: const Key('batch-product'),
              onPressed: () async {
                final p = await pickProduct(context, ref);
                if (p != null) setState(() => _product = p);
              },
              icon: const Icon(Icons.inventory_2_outlined),
              label: Text(
                _product?.name ?? l.expiryChooseProduct,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
              ),
            ),
            const SizedBox(height: SlsSpace.md),
            TextField(
              key: const Key('batch-date'),
              controller: _date,
              textDirection: TextDirection.ltr,
              keyboardType: TextInputType.datetime,
              decoration: InputDecoration(
                labelText: l.expiryDateLabel,
                hintText: '2027-03-31',
                suffixIcon: IconButton(
                  tooltip: l.expiryDateLabel,
                  icon: const Icon(Icons.calendar_month_outlined),
                  onPressed: _pickDate,
                ),
              ),
            ),
            const SizedBox(height: SlsSpace.sm),
            TextField(
              key: const Key('batch-no'),
              controller: _batch,
              textDirection: TextDirection.ltr,
              decoration: InputDecoration(labelText: l.expiryBatchNo),
            ),
            const SizedBox(height: SlsSpace.sm),
            TextField(
              key: const Key('batch-qty'),
              controller: _qty,
              keyboardType: TextInputType.number,
              decoration: InputDecoration(labelText: l.expiryQtyLabel),
            ),
            if (_error != null) ...[
              const SizedBox(height: SlsSpace.sm),
              Text(_error!, style: TextStyle(color: Theme.of(context).colorScheme.error)),
            ],
          ],
        ),
      ),
      actions: [
        TextButton(onPressed: () => Navigator.pop(context), child: Text(l.cancel)),
        FilledButton(key: const Key('batch-save'), onPressed: _save, child: Text(l.save)),
      ],
    );
  }
}
