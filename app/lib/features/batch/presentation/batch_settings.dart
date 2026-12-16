import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:sls_layout/sls_layout.dart';

import '../../../data/repositories/printer_repository.dart';
import '../../../designsystem/tokens.dart';
import '../../../shared/l10n/gen/app_localizations.dart';
import '../../data/application/data_import_service.dart';
import '../../printing/application/printing_providers.dart';
import '../application/batch_controller.dart';

/// Source, column mapping, copies, range and printer.
class BatchSettings extends ConsumerWidget {
  const BatchSettings({super.key, required this.designId});
  final String designId;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l = AppLocalizations.of(context);
    final t = Theme.of(context).textTheme;
    final s = ref.watch(batchControllerProvider(designId));
    final ctrl = ref.read(batchControllerProvider(designId).notifier);
    final sources = ref.watch(dataSourcesProvider).value ?? const [];
    final printers = ref.watch(printersProvider).value ?? const <PrinterSetup>[];
    final fields = s.fields.toList()..sort();
    Widget section(String title, List<Widget> children) => Padding(
      padding: const EdgeInsets.only(bottom: SlsSpace.lg),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Text(title, style: t.titleSmall),
          const SizedBox(height: SlsSpace.sm),
          ...children,
        ],
      ),
    );
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        section(l.dataSource, [
          // Sources stream in after a deep link (?source=): only select an
          // id that is in the list, and rebuild the field when it arrives.
          DropdownButtonFormField<String?>(
            key: ValueKey('batch-source-${s.sourceId}-${sources.length}'),
            initialValue: sources.any((x) => x.id == s.sourceId) ? s.sourceId : null,
            isExpanded: true,
            hint: Text(l.chooseDataSource),
            items: [
              DropdownMenuItem(value: null, child: Text(l.sampleData)),
              for (final x in sources)
                DropdownMenuItem(
                  value: x.id,
                  child: Text('${x.name} · ${l.rowsCount(x.rowCount)}'),
                ),
            ],
            onChanged: ctrl.selectSource,
          ),
        ]),
        if (s.sourceId != null && fields.isNotEmpty)
          section(l.fieldMapping, [
            for (final f in fields)
              Padding(
                padding: const EdgeInsets.only(bottom: SlsSpace.sm),
                child: Row(
                  children: [
                    Expanded(child: Text(f, style: t.labelLarge)),
                    const Icon(Icons.link_rounded, size: 18),
                    const SizedBox(width: SlsSpace.sm),
                    Expanded(
                      flex: 2,
                      child: DropdownButtonFormField<String?>(
                        key: Key('map-$f'),
                        initialValue: s.mapping.columns[f] ?? (s.columns.contains(f) ? f : null),
                        isExpanded: true,
                        items: [
                          DropdownMenuItem(value: null, child: Text(l.unmapped)),
                          for (final c in s.columns) DropdownMenuItem(value: c, child: Text(c)),
                        ],
                        onChanged: (v) => ctrl.setMapping(f, v),
                      ),
                    ),
                  ],
                ),
              ),
          ]),
        section(l.copies, [
          Row(
            children: [
              Expanded(child: Text(l.copiesPerRecord)),
              IconButton(
                icon: const Icon(Icons.remove_rounded),
                tooltip: '-',
                onPressed: s.copies > 1 ? () => ctrl.setCopies(s.copies - 1) : null,
              ),
              Text('${s.copies}', key: const Key('batch-copies'), style: t.titleMedium),
              IconButton(
                icon: const Icon(Icons.add_rounded),
                tooltip: '+',
                onPressed: () => ctrl.setCopies(s.copies + 1),
              ),
            ],
          ),
          if (s.sourceId != null)
            DropdownButtonFormField<String?>(
              key: const Key('batch-copies-field'),
              initialValue: s.copiesField,
              isExpanded: true,
              decoration: InputDecoration(labelText: l.copiesFromColumn),
              items: [
                DropdownMenuItem(value: null, child: Text(l.none)),
                for (final c in s.columns) DropdownMenuItem(value: c, child: Text(c)),
              ],
              onChanged: ctrl.setCopiesField,
            ),
        ]),
        if (s.rows.length > 1)
          section('${l.rangeFrom} / ${l.rangeTo}', [
            RangeSlider(
              values: RangeValues((s.from ?? 1).toDouble(), (s.to ?? s.rows.length).toDouble()),
              min: 1,
              max: s.rows.length.toDouble(),
              divisions: s.rows.length - 1,
              labels: RangeLabels('${s.from ?? 1}', '${s.to ?? s.rows.length}'),
              onChanged: (v) => ctrl.setRange(v.start.round(), v.end.round()),
            ),
          ]),
        section(l.printers, [
          DropdownButtonFormField<String?>(
            key: const Key('batch-printer'),
            initialValue: printers.any((p) => p.info.id == s.printer?.info.id)
                ? s.printer?.info.id
                : null,
            isExpanded: true,
            hint: Text(l.noPrinterSelected),
            items: [
              for (final p in printers)
                DropdownMenuItem(value: p.info.id, child: Text(p.info.displayName)),
            ],
            onChanged: (id) => ctrl.setPrinter(printers.where((p) => p.info.id == id).firstOrNull),
          ),
        ]),
        Text(l.systemFields, style: t.labelSmall),
        Text(systemFieldNames.join('  '), style: t.bodySmall, textDirection: TextDirection.ltr),
        const SizedBox(height: SlsSpace.xl),
      ],
    );
  }
}
