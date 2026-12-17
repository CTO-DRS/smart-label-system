import 'package:flutter/material.dart';
import 'package:sls_assistant/sls_assistant.dart';
import 'package:sls_core/sls_core.dart';

import '../../../designsystem/tokens.dart';
import '../../../shared/l10n/gen/app_localizations.dart';

Map<String, Object?> _m(Object? v) => (v as Map?)?.cast<String, Object?>() ?? const {};

/// The answer field for one wizard question. [onChanged] gets the answer in
/// the shape `WizardAnswers` reads; [onSubmit] moves to the next question
/// (choices advance on tap, text fields on Enter).
class QuestionInput extends StatelessWidget {
  const QuestionInput({
    super.key,
    required this.question,
    required this.value,
    required this.onChanged,
    required this.onSubmit,
    this.onScan,
  });
  final Question question;
  final Object? value;
  final ValueChanged<Object?> onChanged;
  final VoidCallback onSubmit;

  /// Camera scan for the bar code question (Android only).
  final VoidCallback? onScan;

  @override
  Widget build(BuildContext context) {
    final lang = Localizations.localeOf(context).languageCode;
    final l = AppLocalizations.of(context);
    final q = question;
    Widget chips(String? selected, ValueChanged<String> pick, {bool advance = false}) => Wrap(
      spacing: SlsSpace.sm,
      runSpacing: SlsSpace.sm,
      children: [
        for (final o in q.options)
          ChoiceChip(
            key: Key('opt-${q.id}-${o.value}'),
            label: Text(o.label.of(lang)),
            selected: selected == o.value,
            onSelected: (_) {
              pick(o.value);
              if (advance) onSubmit();
            },
          ),
      ],
    );
    Widget field(String? text, String hint, ValueChanged<String> f, {TextInputType? kb}) =>
        _TextBox(
          key: Key('ans-${q.id}-$hint'),
          initial: text ?? '',
          hint: hint,
          keyboard: kb,
          onChanged: f,
          onSubmit: onSubmit,
        );
    switch (q.type) {
      case QuestionType.choice:
        return chips(value as String?, onChanged, advance: true);
      case QuestionType.text:
        return field(value as String?, l.textAnswerHint, onChanged);
      case QuestionType.number:
        return field(value?.toString(), l.textAnswerHint, (s) => onChanged(num.tryParse(s)));
      case QuestionType.money:
        final m = _m(value);
        return field(
          m['amount'] as String?,
          l.priceAmount,
          (s) => onChanged({'amount': s, 'currency': m['currency'] ?? 'SAR'}),
          kb: const TextInputType.numberWithOptions(decimal: true),
        );
      case QuestionType.barcode:
        return _BarcodeInput(
          q: q,
          value: _m(value),
          onChanged: onChanged,
          chips: chips,
          onScan: onScan,
        );
      case QuestionType.date:
        final m = _m(value);
        void set(String k, Object? v) => onChanged({...m, k: v});
        return Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            chips((m['kind'] as String?) ?? 'expiry', (v) => set('kind', v)),
            const SizedBox(height: SlsSpace.md),
            SegmentedButton<String>(
              key: const Key('ans-calendar'),
              segments: [
                ButtonSegment(value: 'gregorian', label: Text(l.calendarGregorian)),
                ButtonSegment(value: 'hijri', label: Text(l.calendarHijri)),
              ],
              selected: {(m['calendar'] as String?) ?? 'gregorian'},
              onSelectionChanged: (s) => set('calendar', s.first),
            ),
            const SizedBox(height: SlsSpace.md),
            field(
              m['value'] as String?,
              l.dateValue,
              (s) => set('value', s),
              kb: TextInputType.datetime,
            ),
          ],
        );
      case QuestionType.size:
        final m = _m(value);
        String mm(Object? h) => h == null ? '' : '${(h as num) / 100}'.replaceAll('.0', '');
        int? hmm(String s) => ((double.tryParse(s) ?? 0) * 100).round().clamp(0, 100000);
        final sel = '${mm(m['w'])}x${mm(m['h'])}';
        return Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            chips(sel, (v) {
              final p = v.split('x');
              onChanged({'w': hmm(p[0]), 'h': hmm(p[1])});
            }),
            const SizedBox(height: SlsSpace.md),
            Row(
              children: [
                Expanded(
                  child: field(
                    mm(m['w']),
                    l.sizeWidthMm,
                    (s) => onChanged({...m, 'w': hmm(s)}),
                    kb: TextInputType.number,
                  ),
                ),
                const SizedBox(width: SlsSpace.md),
                Expanded(
                  child: field(
                    mm(m['h']),
                    l.sizeHeightMm,
                    (s) => onChanged({...m, 'h': hmm(s)}),
                    kb: TextInputType.number,
                  ),
                ),
              ],
            ),
          ],
        );
    }
  }
}

class _BarcodeInput extends StatelessWidget {
  const _BarcodeInput({
    required this.q,
    required this.value,
    required this.onChanged,
    required this.chips,
    this.onScan,
  });
  final VoidCallback? onScan;
  final Question q;
  final Map<String, Object?> value;
  final ValueChanged<Object?> onChanged;
  final Widget Function(String?, ValueChanged<String>, {bool advance}) chips;

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    final type = (value['type'] as String?) ?? 'none';
    final code = (value['value'] as String?) ?? '';
    final sym = BarcodeSymbology.values.asNameMap()[type];
    final check = sym == null || code.trim().isEmpty ? null : checkBarcode(sym, code);
    final c = Theme.of(context).colorScheme;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        chips(type, (v) => onChanged({'type': v, 'value': code})),
        if (onScan != null)
          Align(
            alignment: AlignmentDirectional.centerStart,
            child: TextButton.icon(
              key: const Key('ans-scan'),
              onPressed: onScan,
              icon: const Icon(Icons.qr_code_scanner_rounded),
              label: Text(l.scanBarcode),
            ),
          ),
        if (type != 'none') ...[
          const SizedBox(height: SlsSpace.md),
          _TextBox(
            key: ValueKey('ans-barcode-$type'),
            initial: code,
            hint: l.barcodeValue,
            onChanged: (s) => onChanged({'type': type, 'value': s}),
            onSubmit: () {},
          ),
          const SizedBox(height: SlsSpace.sm),
          Wrap(
            spacing: SlsSpace.sm,
            crossAxisAlignment: WrapCrossAlignment.center,
            children: [
              if (sym != null)
                TextButton.icon(
                  key: const Key('ans-generate'),
                  onPressed: () => onChanged({'type': type, 'value': generateBarcode(sym)}),
                  icon: const Icon(Icons.auto_fix_high_rounded),
                  label: Text(l.generateStoreCode),
                ),
              if (check != null && !check.ok)
                Text(barcodeReasonAr(sym!, check.reason!), style: TextStyle(color: c.error)),
              if (check != null && check.ok)
                Text(l.barcodeLooksGood, style: TextStyle(color: c.primary)),
              if (check?.fixed case final fix? when fix != code)
                OutlinedButton(
                  key: const Key('ans-fix'),
                  onPressed: () => onChanged({'type': type, 'value': fix}),
                  child: Text(l.barcodeFixTo(fix)),
                ),
            ],
          ),
        ],
      ],
    );
  }
}

/// A text field that owns its controller, so typing never loses the cursor.
class _TextBox extends StatefulWidget {
  const _TextBox({
    super.key,
    required this.initial,
    required this.hint,
    required this.onChanged,
    required this.onSubmit,
    this.keyboard,
  });
  final String initial, hint;
  final ValueChanged<String> onChanged;
  final VoidCallback onSubmit;
  final TextInputType? keyboard;
  @override
  State<_TextBox> createState() => _TextBoxState();
}

class _TextBoxState extends State<_TextBox> {
  late final _c = TextEditingController(text: widget.initial);

  @override
  void didUpdateWidget(_TextBox old) {
    super.didUpdateWidget(old);
    final a = widget.initial, b = _c.text;
    if (a == b) return;
    final na = num.tryParse(a);
    if (na != null && na == num.tryParse(b)) return; // "5." vs "5"
    _c.text = a; // generated or fixed from outside
  }

  @override
  void dispose() {
    _c.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => TextField(
    controller: _c,
    keyboardType: widget.keyboard,
    decoration: InputDecoration(labelText: widget.hint),
    onChanged: widget.onChanged,
    onSubmitted: (_) => widget.onSubmit(),
  );
}
