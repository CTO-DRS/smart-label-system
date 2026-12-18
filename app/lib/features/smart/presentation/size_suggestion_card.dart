import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:sls_assistant/sls_assistant.dart';
import 'package:sls_core/sls_core.dart';
import 'package:sls_printing/sls_printing.dart';

import '../../../designsystem/tokens.dart';
import '../../../shared/l10n/gen/app_localizations.dart';
import '../../../data/repositories/printer_repository.dart';
import '../../printing/application/printer_discovery.dart';
import '../../printing/application/printing_providers.dart';

/// Inputs for «مقاس أنسب»: the default printer's dpi and head width (a
/// 203 dpi, 104 mm head when no printer is set up yet) and every stock
/// (built-in and the user's).
final sizeInputsProvider = Provider<({int dpi, int headHmm, List<LabelStockPreset> stocks})>((ref) {
  final printers = ref.watch(printersProvider).value ?? const <PrinterSetup>[];
  final def = printers.where((p) => p.isDefault).firstOrNull ?? printers.firstOrNull;
  final stocks = ref.watch(presetLibraryProvider).value?.stocks ?? const <LabelStockPreset>[];
  return (dpi: def?.info.dpi ?? 203, headHmm: def?.info.maxWidthHmm ?? 10400, stocks: stocks);
});

/// «مقاس أنسب»: the smallest stock the design stays readable on, why (in
/// Arabic, from the engine), and «طبّق المقاس» which scales the design.
class SizeSuggestionCard extends ConsumerWidget {
  const SizeSuggestionCard({super.key, required this.document, required this.onApply});
  final LabelDocument document;
  final void Function(LabelDocument scaled) onApply;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l = AppLocalizations.of(context);
    final t = Theme.of(context).textTheme;
    final c = Theme.of(context).colorScheme;
    final i = ref.watch(sizeInputsProvider);
    if (i.stocks.isEmpty) return const SizedBox.shrink();
    final s = LabelSizeAdvisor.suggest(
      document,
      dpi: i.dpi,
      headWidthHmm: i.headHmm,
      stocks: i.stocks,
    );
    final stock = s.stock;
    final canApply = stock != null && !s.isCurrent;
    return Card(
      key: const Key('size-suggest'),
      margin: EdgeInsets.zero,
      color: c.secondaryContainer,
      child: Padding(
        padding: const EdgeInsets.all(SlsSpace.md),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Row(
              children: [
                Icon(Icons.aspect_ratio_rounded, color: c.onSecondaryContainer),
                const SizedBox(width: SlsSpace.sm),
                Expanded(child: Text(l.sizeSuggestTitle, style: t.titleSmall)),
                if (stock != null)
                  Text(
                    '\u2066${_mm(stock.widthHmm)} × ${_mm(stock.heightHmm)}\u2069 ${l.mm}',
                    key: const Key('size-suggest-size'),
                    style: t.titleSmall,
                  ),
              ],
            ),
            const SizedBox(height: SlsSpace.xs),
            Text(s.reason, key: const Key('size-suggest-reason'), style: t.bodyMedium),
            if (s.skippedTooWide > 0)
              Text(l.sizeSkippedWide('${s.skippedTooWide}'), style: t.bodySmall),
            if (canApply) ...[
              const SizedBox(height: SlsSpace.sm),
              Align(
                alignment: AlignmentDirectional.centerStart,
                child: FilledButton.tonalIcon(
                  key: const Key('size-apply'),
                  onPressed: () =>
                      onApply(LabelSizeAdvisor.apply(document, stock.widthHmm, stock.heightHmm)),
                  icon: const Icon(Icons.photo_size_select_small_rounded),
                  label: Text(l.sizeApply('${(s.scale * 100).round()}')),
                ),
              ),
            ],
          ],
        ),
      ),
    );
  }
}

String _mm(int hmm) => hmm % 100 == 0 ? '${hmm ~/ 100}' : (hmm / 100).toStringAsFixed(1);

/// Opens [SizeSuggestionCard] in a bottom sheet (editor menu).
Future<void> showSizeSuggestion(
  BuildContext context,
  LabelDocument doc,
  void Function(LabelDocument) onApply,
) => showModalBottomSheet<void>(
  context: context,
  showDragHandle: true,
  builder: (ctx) => SafeArea(
    child: Padding(
      padding: const EdgeInsets.fromLTRB(SlsSpace.xl, 0, SlsSpace.xl, SlsSpace.xl),
      child: SizeSuggestionCard(
        document: doc,
        onApply: (d) {
          Navigator.of(ctx).pop();
          onApply(d);
        },
      ),
    ),
  ),
);
