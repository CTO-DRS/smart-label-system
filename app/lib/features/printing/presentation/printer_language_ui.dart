import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:sls_printing/sls_printing.dart';

import '../../../data/repositories/printer_repository.dart';
import '../../../designsystem/surfaces.dart';
import '../../../designsystem/tokens.dart';
import '../../../shared/l10n/gen/app_localizations.dart';
import '../application/printing_providers.dart';
import 'print_feedback.dart';

/// Display name of a command language.
String languageLabel(AppLocalizations l, PrinterLanguage lang) => switch (lang) {
  PrinterLanguage.epl2 => 'EPL2',
  PrinterLanguage.zpl => 'ZPL II',
  PrinterLanguage.raster => l.languageRaster,
  PrinterLanguage.tspl => l.langTspl,
  PrinterLanguage.escpos => l.langEscpos,
  PrinterLanguage.cpcl => l.langCpcl,
  PrinterLanguage.systemDriver => l.langSystemDriver,
};

/// Languages in the order the pickers list them.
const pickerLanguages = [
  PrinterLanguage.systemDriver,
  PrinterLanguage.zpl,
  PrinterLanguage.epl2,
  PrinterLanguage.tspl,
  PrinterLanguage.escpos,
  PrinterLanguage.cpcl,
  PrinterLanguage.raster,
];

/// Dropdown over every supported language.
class LanguagePicker extends StatelessWidget {
  const LanguagePicker({super.key, required this.value, required this.onChanged, this.label});
  final PrinterLanguage value;
  final ValueChanged<PrinterLanguage> onChanged;
  final String? label;

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    return DropdownButtonFormField<PrinterLanguage>(
      key: const Key('language-picker'),
      initialValue: value,
      decoration: InputDecoration(
        labelText: label ?? l.printerLanguage,
        border: const OutlineInputBorder(),
        helperText: value == PrinterLanguage.systemDriver ? l.systemDriverNote : null,
        helperMaxLines: 3,
      ),
      items: [
        for (final lang in pickerLanguages)
          DropdownMenuItem(value: lang, child: Text(languageLabel(l, lang))),
      ],
      onChanged: (v) => onChanged(v!),
    );
  }
}

/// "High confidence · 85 %" pill coloured by level.
class ConfidencePill extends StatelessWidget {
  const ConfidencePill(this.suggestion, {super.key});
  final PrinterSuggestion suggestion;

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    final (text, color) = switch (suggestion.level) {
      ConfidenceLevel.high => (l.confidenceHigh, SlsColors.tealDeep),
      ConfidenceLevel.medium => (l.confidenceMedium, SlsColors.amber),
      ConfidenceLevel.low => (l.confidenceLow, SlsColors.graphite),
    };
    return StatusPill(label: '$text · ${(suggestion.confidence * 100).round()}%', color: color);
  }
}

/// Sends the calibration label, asks "did it print correctly?" and returns
/// true on yes. On no, shows what to try next. Errors become a snack bar.
Future<bool> testAndAsk(BuildContext context, WidgetRef ref, PrinterSetup setup) async {
  final l = AppLocalizations.of(context);
  try {
    await ref.read(printServiceProvider).sendTestLabel(setup);
  } on Object catch (e) {
    if (context.mounted) showSnack(context, printErrorText(l, e));
    return false;
  }
  if (!context.mounted) return false;
  final ok = await showDialog<bool>(
    context: context,
    barrierDismissible: false,
    builder: (ctx) => AlertDialog(
      icon: const Icon(Icons.fact_check_outlined),
      title: Text(l.didItPrint),
      content: Text(l.didItPrintHint),
      actions: [
        TextButton(
          key: const Key('printed-no'),
          onPressed: () => Navigator.pop(ctx, false),
          child: Text(l.printedNo),
        ),
        FilledButton(
          key: const Key('printed-yes'),
          onPressed: () => Navigator.pop(ctx, true),
          child: Text(l.printedYes),
        ),
      ],
    ),
  );
  if (ok != true && context.mounted) {
    await showDialog<void>(
      context: context,
      builder: (ctx) => AlertDialog(
        content: Text(l.notPrintedTips),
        actions: [TextButton(onPressed: () => Navigator.pop(ctx), child: Text(l.continueAction))],
      ),
    );
  }
  return ok == true;
}

/// Space between stacked form rows.
const formGap = SizedBox(height: SlsSpace.md);
