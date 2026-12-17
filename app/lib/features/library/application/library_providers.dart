import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:sls_import/sls_import.dart';

import '../../../app/providers.dart';
import '../../../app/router.dart';
import '../../../data/repositories/design_repository.dart';
import '../../../designsystem/tokens.dart';
import '../../../shared/l10n/gen/app_localizations.dart';
import '../../data/application/data_import_service.dart';
import 'product_repository.dart';

final productRepositoryProvider = Provider<ProductRepository>(
  (ref) => ProductRepository(ref.watch(databaseProvider), ref.watch(auditRepositoryProvider)),
);

/// Products matching a search text (empty = all), live.
final productsProvider = StreamProvider.autoDispose.family<List<ProductRecord>, String>(
  (ref, q) => ref.watch(productRepositoryProvider).watch(query: q),
);

/// Turns products into a batch data source (one record per product, fields
/// `name price barcode sku unit expiry notes`). Returns the source id.
Future<String> productsToDataSource(
  WidgetRef ref,
  List<ProductRecord> ps,
  String name, {
  DateTime? today,
}) {
  final day = today ?? DateTime.now();
  const cols = ['name', 'price', 'barcode', 'sku', 'unit', 'expiry', 'notes'];
  final r = ImportResult(
    format: ImportFormat.json,
    columns: cols,
    rows: [
      for (final (i, p) in ps.indexed) ImportedRow(i + 1, {...p.fields(today: day)}),
    ],
  );
  return ref.read(dataSourceRepositoryProvider).save(name, r);
}

/// Asks which design to print [ps] with, then opens the batch page.
Future<void> batchPrintProducts(BuildContext context, WidgetRef ref, List<ProductRecord> ps) async {
  final l = AppLocalizations.of(context);
  final designs = await ref.read(designRepositoryProvider).watchRecent(limit: 200).first;
  if (!context.mounted) return;
  final id = await pickDesign(context, l, designs);
  if (id == null || !context.mounted) return;
  final source = await productsToDataSource(ref, ps, l.productLibrary);
  if (context.mounted) context.push('${Routes.batch(id)}?source=$source');
}

Future<String?> pickDesign(BuildContext context, AppLocalizations l, List<DesignSummary> designs) =>
    showDialog<String>(
      context: context,
      builder: (ctx) => SimpleDialog(
        key: const Key('pick-design'),
        title: Text(l.pickDesignForBatch),
        children: [
          if (designs.isEmpty)
            Padding(padding: const EdgeInsets.all(SlsSpace.xl), child: Text(l.noDesignsYet)),
          for (final d in designs)
            SimpleDialogOption(
              key: Key('pick-design-${d.id}'),
              onPressed: () => Navigator.pop(ctx, d.id),
              child: Text(d.name),
            ),
        ],
      ),
    );
