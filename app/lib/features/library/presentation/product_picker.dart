import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:sls_import/sls_import.dart';

import '../../../designsystem/components.dart';
import '../../../designsystem/tokens.dart';
import '../../../shared/l10n/gen/app_localizations.dart';
import '../../scan/barcode_scanner.dart';
import '../application/library_providers.dart';

/// «اختر من المكتبة»: a sheet with search (and scan on Android) that
/// returns the chosen product. A scanned code found in the library is
/// returned at once.
Future<ProductRecord?> pickProduct(BuildContext context, WidgetRef ref) =>
    showModalBottomSheet<ProductRecord>(
      context: context,
      isScrollControlled: true,
      showDragHandle: true,
      builder: (_) =>
          SizedBox(height: MediaQuery.sizeOf(context).height * 0.7, child: const ProductPicker()),
    );

/// «5.50 SAR · 6281007031233 · M-1». Each part is a left-to-right
/// isolate so Arabic (RTL) layout keeps price and currency together.
String productSubtitle(ProductRecord p, {bool sku = false}) => [
  '${p.priceText} ${p.currency}',
  ?p.barcode,
  if (sku && p.sku.isNotEmpty) p.sku,
].map((s) => '\u2066$s\u2069').join(' · ');

class ProductPicker extends ConsumerStatefulWidget {
  const ProductPicker({super.key});
  @override
  ConsumerState<ProductPicker> createState() => _ProductPickerState();
}

class _ProductPickerState extends ConsumerState<ProductPicker> {
  String _q = '';
  final _c = TextEditingController();

  @override
  void dispose() {
    _c.dispose();
    super.dispose();
  }

  Future<void> _scan() async {
    final r = await scanAndLookup(context, ref);
    if (r == null || !mounted) return;
    if (r.product != null) {
      Navigator.pop(context, r.product);
      return;
    }
    setState(() => _q = _c.text = r.code);
  }

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    final list = ref.watch(productsProvider(_q.trim())).value;
    final scan = ref.watch(barcodeScannerProvider).available;
    return Column(
      key: const Key('product-picker'),
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: SlsSpace.lg),
          child: Text(l.pickProduct, style: Theme.of(context).textTheme.titleMedium),
        ),
        Padding(
          padding: const EdgeInsets.all(SlsSpace.lg),
          child: TextField(
            key: const Key('picker-search'),
            controller: _c,
            autofocus: !scan,
            onChanged: (v) => setState(() => _q = v),
            decoration: InputDecoration(
              hintText: l.librarySearch,
              prefixIcon: const Icon(Icons.search_rounded),
              suffixIcon: scan
                  ? IconButton(
                      key: const Key('picker-scan'),
                      tooltip: l.scanBarcode,
                      icon: const Icon(Icons.qr_code_scanner_rounded),
                      onPressed: _scan,
                    )
                  : null,
            ),
          ),
        ),
        Expanded(
          child: list == null
              ? const Center(child: CircularProgressIndicator())
              : list.isEmpty
              ? EmptyState(icon: Icons.inventory_2_outlined, message: l.libraryEmpty)
              : ListView.builder(
                  itemCount: list.length,
                  itemBuilder: (_, i) {
                    final p = list[i];
                    return ListTile(
                      key: Key('pick-${p.id}'),
                      title: Text(p.name, maxLines: 1, overflow: TextOverflow.ellipsis),
                      subtitle: Text(productSubtitle(p)),
                      onTap: () => Navigator.pop(context, p),
                    );
                  },
                ),
        ),
      ],
    );
  }
}
