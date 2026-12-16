import 'package:flutter/material.dart';
import 'package:sls_core/sls_core.dart';
import 'package:sls_layout/sls_layout.dart';

import '../../../../designsystem/tokens.dart';
import '../../../../shared/l10n/gen/app_localizations.dart';
import '../../application/editor_controller.dart';
import 'fields.dart';
import 'inspector_kinds.dart' show elementError;

/// Data binding of one text / barcode / QR element: tap a field chip (data
/// or system), tap a format preset, or type either by hand; the live sample
/// shows what the element prints with a plausible record.
class BindingEditor extends StatelessWidget {
  const BindingEditor({super.key, required this.doc, required this.element, required this.ctrl});
  final LabelDocument doc;
  final LabelElement element;
  final EditorController ctrl;

  static const dataFields = [
    'name_ar',
    'name_en',
    'price',
    'barcode',
    'sku',
    'unit',
    'qty',
    'production_date',
    'expiry',
  ];

  /// (label ar, label en, spec). Specs are valid `FormatPipeline`s.
  static const presets = [
    ('ريال', 'SAR', 'currency:SAR:2:ar'),
    ('سعر', 'Price', 'price:2'),
    ('تاريخ', 'Date', 'date:yyyy/MM/dd'),
    ('هجري', 'Hijri', 'hijri:yyyy/MM/dd'),
    ('تسلسل', 'Serial', 'pad:6|prefix:SN'),
    ('أرقام عربية', 'Arabic digits', 'digits:arabic'),
    ('كبيرة', 'Upper', 'upper'),
    ('+30 يوم', '+30 days', 'adddays:30|date:yyyy/MM/dd'),
  ];

  /// What [e] prints with a sample record (or the merge error).
  static String sample(LabelDocument doc, LabelElement e, {DateTime? now}) {
    final one = doc.copyWith(elements: [e]);
    final merged = MergeEngine.merge(
      one,
      SampleData.recordFor(one),
      context: MergeContext(now: now ?? DateTime.now()),
    );
    final out = merged.document.elements.firstOrNull;
    return switch (out) {
      TextElement t => t.text,
      BarcodeElement b => b.data,
      QrElement q => q.data,
      _ => '',
    };
  }

  String? _set(AppLocalizations l, String field, String? format) {
    final f = field.trim();
    final fmt = (format ?? '').trim();
    if (fmt.isNotEmpty && FormatPipeline.tryParse(fmt) == null) return l.invalidFormat;
    final next = element.withCommon(
      binding: () => f.isEmpty ? null : DataBinding(field: f, format: fmt.isEmpty ? null : fmt),
    );
    if (elementError(doc, next) != null) return l.invalidValue;
    ctrl.run(UpdateElements([next]));
    return null;
  }

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    final t = Theme.of(context).textTheme;
    final c = Theme.of(context).colorScheme;
    final ar = Localizations.localeOf(context).languageCode == 'ar';
    final b = element.binding;
    Widget chips(Iterable<Widget> items) =>
        Wrap(spacing: SlsSpace.xs, runSpacing: SlsSpace.xs, children: [...items]);
    return Column(
      key: const Key('binding-editor'),
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Row(
          children: [
            Expanded(child: Text(l.dataBinding, style: t.labelLarge)),
            if (b != null)
              TextButton.icon(
                key: const Key('binding-clear'),
                onPressed: () => _set(l, '', null),
                icon: const Icon(Icons.link_off_rounded, size: 18),
                label: Text(l.unbind),
              ),
          ],
        ),
        const SizedBox(height: SlsSpace.xs),
        Text(l.insertField, style: t.labelSmall),
        const SizedBox(height: SlsSpace.xs),
        chips([
          for (final f in dataFields)
            ChoiceChip(
              key: Key('field-$f'),
              label: Text(f, textDirection: TextDirection.ltr),
              selected: b?.field == f,
              visualDensity: VisualDensity.compact,
              onSelected: (_) => _set(l, f, b?.format),
            ),
        ]),
        const SizedBox(height: SlsSpace.sm),
        Text(l.systemFields, style: t.labelSmall),
        const SizedBox(height: SlsSpace.xs),
        chips([
          for (final f in MergeContext.systemFieldNames)
            ChoiceChip(
              key: Key('field-$f'),
              label: Text(f, textDirection: TextDirection.ltr),
              selected: b?.field == f,
              visualDensity: VisualDensity.compact,
              onSelected: (_) => _set(l, f, b?.format),
            ),
        ]),
        const SizedBox(height: SlsSpace.md),
        CommitField(
          key: const Key('binding-field'),
          label: l.fieldName,
          value: b?.field ?? '',
          textDirection: TextDirection.ltr,
          onCommit: (v) => _set(l, v, b?.format),
        ),
        if (b != null) ...[
          const SizedBox(height: SlsSpace.md),
          Text(l.formatPresets, style: t.labelSmall),
          const SizedBox(height: SlsSpace.xs),
          chips([
            for (final (pa, pe, spec) in presets)
              ChoiceChip(
                key: Key('preset-$spec'),
                label: Text(ar ? pa : pe),
                selected: b.format == spec,
                visualDensity: VisualDensity.compact,
                onSelected: (on) => _set(l, b.field, on ? spec : null),
              ),
          ]),
          const SizedBox(height: SlsSpace.sm),
          CommitField(
            key: const Key('binding-format'),
            label: l.format,
            value: b.format ?? '',
            textDirection: TextDirection.ltr,
            onCommit: (v) => _set(l, b.field, v),
          ),
          const SizedBox(height: SlsSpace.md),
          Container(
            key: const Key('binding-sample'),
            padding: const EdgeInsets.all(SlsSpace.md),
            decoration: BoxDecoration(
              color: SlsColors.paper,
              borderRadius: BorderRadius.circular(SlsRadius.sm),
              border: Border.all(color: SlsColors.paperEdge),
            ),
            child: Row(
              children: [
                Icon(Icons.visibility_outlined, size: 16, color: c.primary),
                const SizedBox(width: SlsSpace.sm),
                Text('${l.previewValue}: ', style: t.labelMedium?.copyWith(color: SlsColors.ink)),
                Expanded(
                  child: Text(
                    sample(doc, element),
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                    style: t.bodyMedium?.copyWith(
                      color: SlsColors.ink,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ),
              ],
            ),
          ),
        ],
      ],
    );
  }
}
