import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:sls_import/sls_import.dart';

import '../../../app/router.dart';
import '../../../designsystem/components.dart';
import '../../../designsystem/surfaces.dart';
import '../../../designsystem/tokens.dart';
import '../../../shared/l10n/gen/app_localizations.dart';
import '../../scan/barcode_scanner.dart';
import '../../smart/presentation/help_button.dart';
import '../../expiry/batch_dialog.dart';
import '../application/library_providers.dart';
import '../application/template_print.dart';
import 'library_actions.dart';
import 'product_form.dart';
import 'product_picker.dart';

/// «مكتبة المنتجات» at /library: search (or scan), add/edit, import/export
/// CSV/XLSX, and select several products to batch print or delete.
class LibraryPage extends ConsumerStatefulWidget {
  const LibraryPage({super.key});
  @override
  ConsumerState<LibraryPage> createState() => _LibraryPageState();
}

class _LibraryPageState extends ConsumerState<LibraryPage> {
  final _search = TextEditingController();
  String _q = '';
  final _selected = <String>{};

  @override
  void dispose() {
    _search.dispose();
    super.dispose();
  }

  void _setQuery(String q) => setState(() {
    _search.text = q;
    _q = q;
  });

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    final actions = LibraryActions(context, ref);
    final products = ref.watch(productsProvider(_q.trim())).value;
    final scan = ref.watch(barcodeScannerProvider).available;
    final c = Theme.of(context).colorScheme;
    final selected = [...?products?.where((p) => _selected.contains(p.id))];
    // Phone: lift the button above the shell's floating bottom bar.
    final phone = MediaQuery.sizeOf(context).width < SlsBreakpoints.wide;
    return Scaffold(
      floatingActionButton: Padding(
        padding: EdgeInsets.only(bottom: phone ? 84 : 0),
        child: FloatingActionButton.extended(
          key: const Key('library-add'),
          onPressed: () => showProductForm(context),
          icon: const Icon(Icons.add_rounded),
          label: Text(l.addProduct),
        ),
      ),
      body: SafeArea(
        bottom: false,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            PageHeader(
              title: l.productLibrary,
              actions: [
                const HelpButton(screen: 'library'),
                PopupMenuButton<String>(
                  key: const Key('library-menu'),
                  onSelected: (v) => switch (v) {
                    'import' => actions.importFile(),
                    'export' => actions.exportCsv(),
                    _ => context.go(v),
                  },
                  itemBuilder: (_) => [
                    PopupMenuItem(value: 'import', child: Text(l.importProducts)),
                    PopupMenuItem(value: 'export', child: Text(l.exportProducts)),
                    const PopupMenuDivider(),
                    PopupMenuItem(value: Routes.expiry, child: Text(l.expiryTitle)),
                    PopupMenuItem(value: Routes.gs1, child: Text(l.libraryGs1)),
                    PopupMenuItem(value: Routes.scale, child: Text(l.libraryScale)),
                  ],
                ),
              ],
            ),
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: SlsSpace.xl),
              child: TextField(
                key: const Key('library-search'),
                controller: _search,
                onChanged: (v) => setState(() => _q = v),
                decoration: InputDecoration(
                  hintText: l.librarySearch,
                  prefixIcon: Icon(Icons.search_rounded, color: c.onSurfaceVariant),
                  suffixIcon: scan
                      ? IconButton(
                          key: const Key('library-scan'),
                          tooltip: l.scanBarcode,
                          icon: const Icon(Icons.qr_code_scanner_rounded),
                          onPressed: () => actions.scanToSearch(_setQuery),
                        )
                      : null,
                ),
              ),
            ),
            if (selected.isNotEmpty)
              Padding(
                padding: const EdgeInsets.fromLTRB(SlsSpace.xl, SlsSpace.md, SlsSpace.xl, 0),
                child: Row(
                  children: [
                    Expanded(child: Text(l.selectedCount(selected.length))),
                    IconButton(
                      key: const Key('library-delete'),
                      tooltip: l.delete,
                      icon: const Icon(Icons.delete_outline_rounded),
                      onPressed: () async {
                        await actions.delete(selected);
                        setState(_selected.clear);
                      },
                    ),
                    FilledButton.icon(
                      key: const Key('library-batch'),
                      onPressed: () => batchPrintProducts(context, ref, selected),
                      icon: const Icon(Icons.print_rounded),
                      label: Text(l.batchFromProducts),
                    ),
                  ],
                ),
              ),
            const SizedBox(height: SlsSpace.md),
            Expanded(
              child: products == null
                  ? const Center(child: CircularProgressIndicator())
                  : products.isEmpty
                  ? EmptyState(icon: Icons.inventory_2_outlined, message: l.libraryEmpty)
                  : ListView.builder(
                      padding: const EdgeInsets.fromLTRB(SlsSpace.lg, 0, SlsSpace.lg, 120),
                      itemCount: products.length,
                      itemBuilder: (_, i) => _row(context, products[i]),
                    ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _row(BuildContext context, ProductRecord p) {
    final l = AppLocalizations.of(context);
    final on = _selected.contains(p.id);
    final sub = productSubtitle(p, sku: true);
    return Card(
      child: ListTile(
        key: Key('product-${p.id}'),
        leading: Checkbox(
          key: Key('select-${p.id}'),
          value: on,
          onChanged: (_) => setState(() => on ? _selected.remove(p.id) : _selected.add(p.id)),
        ),
        title: Text(p.name, maxLines: 1, overflow: TextOverflow.ellipsis),
        subtitle: Text(sub, maxLines: 1, overflow: TextOverflow.ellipsis),
        trailing: PopupMenuButton<String>(
          key: Key('product-menu-${p.id}'),
          onSelected: (v) => v == 'print'
              ? printWithTemplate(context, ref, p)
              : showBatchDialog(context, ref, product: p),
          itemBuilder: (_) => [
            PopupMenuItem(
              key: const Key('product-print-template'),
              value: 'print',
              child: Text(l.printWithTemplate),
            ),
            PopupMenuItem(value: 'batch', child: Text(l.expiryAddBatch)),
          ],
        ),
        onTap: () => showProductForm(context, product: p),
      ),
    );
  }
}
