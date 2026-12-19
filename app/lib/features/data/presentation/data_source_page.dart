import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../app/router.dart';
import '../../../designsystem/tokens.dart';
import '../../../shared/l10n/gen/app_localizations.dart';
import '../../home/application/home_providers.dart';
import '../application/data_import_service.dart';
import '../../smart/presentation/help_button.dart';

/// One data set: columns, a table preview with problem rows marked, and
/// "print with a design".
class DataSourcePage extends ConsumerWidget {
  const DataSourcePage({super.key, required this.sourceId});
  final String sourceId;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l = AppLocalizations.of(context);
    final c = Theme.of(context).colorScheme;
    final sources = ref.watch(dataSourcesProvider).value ?? const [];
    final s = sources.where((x) => x.id == sourceId).firstOrNull;
    final rows = ref.watch(dataRowsProvider(sourceId));
    return Scaffold(
      appBar: AppBar(
        leading: IconButton(
          tooltip: MaterialLocalizations.of(context).backButtonTooltip,
          icon: const BackButtonIcon(),
          onPressed: () => context.go(Routes.data),
        ),
        title: Text(s?.name ?? l.dataSource),
        actions: [
          const HelpButton(screen: 'data'),
          IconButton(
            tooltip: l.deleteSource,
            icon: const Icon(Icons.delete_outline_rounded),
            onPressed: () async {
              await ref.read(dataSourceRepositoryProvider).delete(sourceId);
              if (context.mounted) context.go(Routes.data);
            },
          ),
        ],
      ),
      // Phone: lift the button above the shell's floating bottom bar.
      floatingActionButton: Padding(
        padding: EdgeInsets.only(
          bottom: MediaQuery.sizeOf(context).width < SlsBreakpoints.wide ? 84 : 0,
        ),
        child: FloatingActionButton.extended(
          key: const Key('source-batch'),
          onPressed: () => _pickDesign(context, ref),
          icon: const Icon(Icons.print_rounded),
          label: Text(l.batchPrint),
        ),
      ),
      body: rows.when(
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (e, _) => Center(child: Text(l.operationFailed('$e'))),
        data: (list) {
          final cols =
              s?.columns ?? (list.isEmpty ? const <String>[] : list.first.values.keys.toList());
          return ListView(
            padding: const EdgeInsets.fromLTRB(SlsSpace.xl, SlsSpace.md, SlsSpace.xl, 200),
            children: [
              Wrap(
                spacing: SlsSpace.sm,
                runSpacing: SlsSpace.sm,
                children: [
                  Chip(label: Text(l.rowsCount(list.length))),
                  Chip(label: Text(l.columnsCount(cols.length))),
                  if (list.any((r) => !r.valid))
                    Chip(label: Text(l.invalidRows(list.where((r) => !r.valid).length))),
                ],
              ),
              const SizedBox(height: SlsSpace.md),
              SingleChildScrollView(
                scrollDirection: Axis.horizontal,
                child: DataTable(
                  headingRowColor: WidgetStatePropertyAll(c.surfaceContainerHigh),
                  columns: [
                    const DataColumn(label: Text('#')),
                    for (final k in cols) DataColumn(label: Text(k)),
                  ],
                  rows: [
                    for (final r in list.take(200))
                      DataRow(
                        color: r.valid
                            ? null
                            : WidgetStatePropertyAll(c.errorContainer.withValues(alpha: 0.4)),
                        cells: [
                          DataCell(Text('${r.rowNo}')),
                          for (final k in cols)
                            DataCell(
                              Text(
                                '${r.values[k] ?? ''}',
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                              ),
                            ),
                        ],
                      ),
                  ],
                ),
              ),
            ],
          );
        },
      ),
    );
  }

  Future<void> _pickDesign(BuildContext context, WidgetRef ref) async {
    final l = AppLocalizations.of(context);
    final designs = ref.read(recentDesignsProvider).value ?? const [];
    final id = await showDialog<String>(
      context: context,
      builder: (ctx) => SimpleDialog(
        title: Text(l.recentDesigns),
        children: [
          if (designs.isEmpty)
            Padding(padding: const EdgeInsets.all(SlsSpace.xl), child: Text(l.noDesignsYet)),
          for (final d in designs)
            SimpleDialogOption(onPressed: () => Navigator.pop(ctx, d.id), child: Text(d.name)),
        ],
      ),
    );
    if (id != null && context.mounted) context.push('${Routes.batch(id)}?source=$sourceId');
  }
}
