import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:sls_assistant/sls_assistant.dart';
import 'package:sls_core/sls_core.dart';

import '../../../designsystem/tokens.dart';
import '../../../shared/l10n/gen/app_localizations.dart';
import '../../designs/design_service.dart';
import '../application/smart_providers.dart';
import 'tip_banner.dart';

/// Guidance strip on top of the editor: invalid barcode (with the fix),
/// label bigger than the loaded roll (shrink), Arabic sent as a bitmap on
/// EPL2/ZPL printers. Fixes go through [onReplace] so they can be undone.
class EditorTips extends ConsumerWidget {
  const EditorTips({super.key, required this.document, required this.onReplace});
  final LabelDocument document;
  final bool Function(LabelDocument) onReplace;

  LabelDocument _barcode(LabelDocument d, {required bool generate}) => d.copyWith(
    elements: [
      for (final e in d.elements)
        if (e is BarcodeElement && !checkBarcode(e.symbology, e.data).ok)
          e.copyWith(
            data: generate
                ? generateBarcode(e.symbology)
                : checkBarcode(e.symbology, e.data).fixed ?? e.data,
          )
        else
          e,
    ],
  );

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final pf = ref.watch(printerFactsProvider);
    final facts = documentFacts(document, printerLanguage: pf.language, stockW: pf.w, stockH: pf.h)
      ..[Facts.printerLanguage] = pf.language?.toUpperCase();
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: SlsSpace.md),
      child: TipBanner(
        key: const Key('editor-tips'),
        facts: facts,
        screen: 'editor',
        max: 1,
        onFix: (arg) async {
          switch (arg) {
            case 'barcode':
              onReplace(_barcode(document, generate: false));
            case 'barcodeGenerate':
              onReplace(_barcode(document, generate: true));
            case 'shrink':
              if (pf.w != null && pf.h != null) onReplace(shrinkToStock(document, pf.w!, pf.h!));
            case 'saveTemplate':
              await ref.read(designServiceProvider).saveAsTemplate(document);
              await ref.read(guidanceMemoryProvider.notifier).master('template');
              if (!context.mounted) return;
              final l = AppLocalizations.of(context);
              ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(l.templateSaved)));
          }
        },
      ),
    );
  }
}
