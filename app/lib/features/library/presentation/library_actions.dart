import '../../../shared/errors/friendly_error.dart';
import 'dart:convert';
import 'dart:typed_data';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:sls_import/sls_import.dart';

import '../../../shared/files/file_access.dart';
import '../../../shared/l10n/gen/app_localizations.dart';
import '../../data/application/data_import_service.dart';
import '../../scan/barcode_scanner.dart';
import '../../smart/application/smart_providers.dart';
import '../application/library_providers.dart';
import 'product_form.dart';

/// Library flows: import, export, delete with undo, scan to find or add.
class LibraryActions {
  LibraryActions(this.context, this.ref);
  final BuildContext context;
  final WidgetRef ref;

  AppLocalizations get l => AppLocalizations.of(context);
  void _toast(String m, {SnackBarAction? action}) =>
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(m), action: action));

  /// Adds the rows of a CSV/XLSX/XLS/JSON file to the library.
  Future<void> importFile() async {
    try {
      final f = await ref
          .read(fileAccessProvider)
          .open(label: l.importProducts, extensions: const ['csv', 'xlsx', 'xls', 'json', 'txt']);
      if (f == null) return;
      await importBytes(f.name, f.bytes);
    } on Object catch (e) {
      _toast(friendlyError(l, e));
    }
  }

  Future<void> importBytes(String name, List<int> bytes) async {
    final r = productsFromImport(DataImportService.parse(name, bytes));
    final n = await ref.read(productRepositoryProvider).addAll(r.products);
    await ref.read(guidanceMemoryProvider.notifier).master('import');
    if (!context.mounted) return;
    _toast(
      r.rejected.isEmpty ? l.productsImported(n) : l.productsImportedSkipped(n, r.rejected.length),
    );
  }

  Future<void> exportCsv() async {
    try {
      final all = await ref.read(productRepositoryProvider).all();
      final saved = await ref
          .read(fileAccessProvider)
          .save(
            suggestedName: 'products.csv',
            label: l.exportProducts,
            extensions: const ['csv'],
            bytes: Uint8List.fromList(utf8.encode(productsToCsv(all))),
            folder: 'exports',
          );
      if (saved != null && context.mounted) _toast(l.productsExported(saved.path));
    } on Object catch (e) {
      _toast(friendlyError(l, e));
    }
  }

  Future<void> delete(List<ProductRecord> ps) async {
    if (ps.isEmpty) return;
    final repo = ref.read(productRepositoryProvider);
    await repo.delete(ps.map((p) => p.id));
    if (!context.mounted) return;
    _toast(
      ps.length == 1 ? l.deletedProduct(ps.single.name) : l.deletedProducts(ps.length),
      action: SnackBarAction(label: l.undo, onPressed: () => repo.restore(ps)),
    );
  }

  /// Scans a code: a library hit goes into the search field; otherwise the
  /// add form opens with the code (and the OFF name when enabled).
  Future<void> scanToSearch(ValueChanged<String> setQuery) async {
    final r = await scanAndLookup(context, ref);
    if (r == null || !context.mounted) return;
    if (r.product != null) {
      setQuery(r.code);
      _toast(l.scanFoundInLibrary(r.product!.name));
      return;
    }
    if (r.offFailed) _toast(l.offFailed);
    await showProductForm(context, barcode: r.code, product: _fromOff(r));
  }

  ProductRecord? _fromOff(ScanResult r) =>
      r.off == null ? null : ProductRecord(name: r.off!.displayName, barcode: r.code);
}
