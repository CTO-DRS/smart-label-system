import '../../../shared/errors/friendly_error.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:path/path.dart' as p;
import 'package:sls_import/sls_import.dart';

import '../../smart/application/smart_providers.dart';
import '../../../app/router.dart';
import '../../../data/repositories/data_source_repository.dart';
import '../../../designsystem/brand.dart';
import '../../../designsystem/illustrations.dart';
import '../../../designsystem/tokens.dart';
import '../../../shared/files/file_access.dart';
import '../../../shared/l10n/gen/app_localizations.dart';
import '../application/data_import_service.dart';
import 'paste_dialog.dart';
import '../../smart/presentation/help_button.dart';

/// Imported data sets (Excel / CSV / JSON / pasted tables).
class DataSourcesPage extends ConsumerWidget {
  const DataSourcesPage({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l = AppLocalizations.of(context);
    final sources = ref.watch(dataSourcesProvider);
    return Scaffold(
      appBar: AppBar(
        title: Text(l.dataSources),
        actions: [
          const HelpButton(screen: 'data'),
          IconButton(
            key: const Key('data-paste'),
            tooltip: l.pasteData,
            icon: const Icon(Icons.content_paste_rounded),
            onPressed: () => pasteAndImport(context, ref),
          ),
          IconButton(
            key: const Key('data-import'),
            tooltip: l.importFile,
            icon: const Icon(Icons.upload_file_rounded),
            onPressed: () => importDataFile(context, ref),
          ),
        ],
      ),
      body: sources.when(
        loading: () => ListView(
          padding: const EdgeInsets.all(SlsSpace.xl),
          children: const [
            Skeleton(height: 72),
            SizedBox(height: SlsSpace.md),
            Skeleton(height: 72),
          ],
        ),
        error: (e, _) => Center(child: Text(friendlyError(l, e))),
        data: (items) => items.isEmpty
            ? _Empty(folder: ref.read(dataImportServiceProvider).folderPath)
            : ListView.separated(
                padding: const EdgeInsets.fromLTRB(SlsSpace.xl, SlsSpace.md, SlsSpace.xl, 120),
                itemCount: items.length,
                separatorBuilder: (_, _) => const SizedBox(height: SlsSpace.md),
                itemBuilder: (_, i) => _SourceCard(source: items[i]),
              ),
      ),
    );
  }
}

/// Opens the native file dialog (Excel / CSV / JSON); falls back to the app
/// imports folder where no native dialog exists.
Future<void> importDataFile(BuildContext context, WidgetRef ref) async {
  final l = AppLocalizations.of(context);
  final messenger = ScaffoldMessenger.of(context);
  PickedFile? picked;
  try {
    picked = await ref
        .read(fileAccessProvider)
        .open(
          label: l.dataFiles,
          extensions: [for (final e in DataImportService.extensions) e.substring(1)],
        );
  } on PickerUnavailable {
    if (context.mounted) await importFromFolder(context, ref);
    return;
  } on Object catch (e) {
    messenger.showSnackBar(SnackBar(content: Text(friendlyError(l, e))));
    return;
  }
  if (picked == null || !context.mounted) return;
  await _importBytes(context, ref, picked.name, picked.bytes);
}

Future<void> _importBytes(BuildContext context, WidgetRef ref, String name, List<int> bytes) async {
  final l = AppLocalizations.of(context);
  final messenger = ScaffoldMessenger.of(context);
  try {
    final id = await ref.read(dataImportServiceProvider).importBytes(name, bytes);
    ref.read(guidanceMemoryProvider.notifier).master('import');
    if (context.mounted) context.go(Routes.dataSource(id));
  } on ImportException catch (e) {
    messenger.showSnackBar(SnackBar(content: Text(friendlyError(l, e))));
  } on Object catch (e) {
    messenger.showSnackBar(SnackBar(content: Text(friendlyError(l, e))));
  }
}

/// Lets the user pick a file from the imports folder and imports it.
Future<void> importFromFolder(BuildContext context, WidgetRef ref) async {
  final l = AppLocalizations.of(context);
  final svc = ref.read(dataImportServiceProvider);
  final files = await svc.candidates();
  if (!context.mounted) return;
  final file = await showDialog<String>(
    context: context,
    builder: (ctx) => SimpleDialog(
      title: Text(l.importFile),
      children: [
        if (files.isEmpty)
          Padding(
            padding: const EdgeInsets.all(SlsSpace.xl),
            child: Text('${l.noImportFiles}\n\n${l.importFolderHint(svc.folderPath ?? '-')}'),
          ),
        for (final f in files)
          SimpleDialogOption(
            onPressed: () => Navigator.pop(ctx, f.path),
            child: Text(p.basename(f.path)),
          ),
      ],
    ),
  );
  if (file == null || !context.mounted) return;
  final bytes = await files.firstWhere((f) => f.path == file).readAsBytes();
  if (context.mounted) await _importBytes(context, ref, p.basename(file), bytes);
}

class _Empty extends StatelessWidget {
  const _Empty({this.folder});
  final String? folder;
  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(SlsSpace.xl),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const EmptyIllustration(),
            const SizedBox(height: SlsSpace.lg),
            Text(l.noDataSources, textAlign: TextAlign.center),
            if (folder != null) ...[
              const SizedBox(height: SlsSpace.sm),
              Text(
                l.importFolderHint(folder!),
                textAlign: TextAlign.center,
                style: Theme.of(context).textTheme.bodySmall,
              ),
            ],
          ],
        ),
      ),
    );
  }
}

class _SourceCard extends StatelessWidget {
  const _SourceCard({required this.source});
  final DataSourceSummary source;

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    final c = Theme.of(context).colorScheme;
    final t = Theme.of(context).textTheme;
    final s = source;
    final icon = switch (s.type) {
      'xlsx' => Icons.grid_on_rounded,
      'json' => Icons.data_object_rounded,
      _ => Icons.description_outlined,
    };
    return PressableScale(
      key: ValueKey('source-${s.id}'),
      semanticLabel: s.name,
      onTap: () => context.go(Routes.dataSource(s.id)),
      child: Container(
        padding: const EdgeInsets.all(SlsSpace.lg),
        decoration: BoxDecoration(
          color: c.surfaceContainerLow,
          borderRadius: BorderRadius.circular(SlsRadius.lg),
          border: Border.all(color: c.outlineVariant),
        ),
        child: Row(
          children: [
            Icon(icon, color: c.primary),
            const SizedBox(width: SlsSpace.md),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(s.name, style: t.titleMedium, maxLines: 1, overflow: TextOverflow.ellipsis),
                  Text(
                    '${l.rowsCount(s.rowCount)} · ${l.columnsCount(s.columns.length)} · ${s.type.toUpperCase()}',
                    style: t.bodySmall,
                  ),
                ],
              ),
            ),
            if (s.invalidCount > 0)
              Chip(
                avatar: Icon(Icons.warning_amber_rounded, size: 16, color: c.tertiary),
                label: Text(l.invalidRows(s.invalidCount)),
              ),
          ],
        ),
      ),
    );
  }
}
