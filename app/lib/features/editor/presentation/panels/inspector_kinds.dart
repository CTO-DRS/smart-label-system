import 'package:flutter/material.dart';
import 'package:sls_core/sls_core.dart';
import 'package:sls_layout/sls_layout.dart';

import '../../../../shared/l10n/gen/app_localizations.dart';
import '../../application/editor_controller.dart';
import 'fields.dart';

/// First validation error for [e] using the core validator (no duplicated
/// rules in the UI), or null.
String? elementError(LabelDocument doc, LabelElement e) {
  final mini = LabelDocument(
    id: doc.id,
    name: doc.name,
    canvas: doc.canvas,
    groups: doc.groups,
    elements: [e],
  );
  for (final i in validateDocument(mini)) {
    if (i.severity == Severity.error) return i.code;
  }
  return null;
}

List<Widget> kindFields(
  BuildContext context,
  AppLocalizations l,
  LabelDocument doc,
  LabelElement e,
  EditorController ctrl,
) {
  String? apply(LabelElement next, String message) {
    if (elementError(doc, next) != null) return message;
    ctrl.run(UpdateElements([next]));
    return null;
  }

  ElementStyle st = e.style;
  final style = <Widget>[];
  if (e is RectElement || e is EllipseElement || e is LineElement) {
    style.add(
      MmField(
        label: l.strokeWidth,
        value: st.strokeWidth,
        min: 0,
        max: Limits.maxStrokeWidth,
        invalidText: l.invalidValue,
        onChanged: (v) =>
            ctrl.run(UpdateElements([e.withCommon(style: st.copyWith(strokeWidth: v))])),
      ),
    );
  }
  if (e is RectElement || e is EllipseElement) {
    style.add(
      SwitchListTile(
        contentPadding: EdgeInsets.zero,
        title: Text(l.fill),
        value: st.fillColor != null,
        onChanged: (on) => ctrl.run(
          UpdateElements([
            e.withCommon(style: st.copyWith(fillColor: () => on ? 0xFF000000 : null)),
          ]),
        ),
      ),
    );
  }

  final specific = switch (e) {
    TextElement() => [
      CommitField(
        key: Key('text-${e.id}'),
        label: l.text,
        value: e.text,
        maxLines: 3,
        onCommit: (v) => apply(e.copyWith(text: v), l.invalidValue),
      ),
      CommitField(
        label: l.fontSize,
        value: st.fontSizePt.toStringAsFixed(
          st.fontSizePt == st.fontSizePt.roundToDouble() ? 0 : 1,
        ),
        keyboardType: const TextInputType.numberWithOptions(decimal: true),
        onCommit: (t) {
          final v = double.tryParse(normalizeDigits(t).replaceAll('٫', '.'));
          if (v == null) return l.invalidValue;
          return apply(e.withCommon(style: st.copyWith(fontSizePt: v)), l.invalidValue);
        },
      ),
      Wrap(
        spacing: 8,
        children: [
          FilterChip(
            label: Text(l.bold),
            selected: st.bold,
            onSelected: (b) =>
                ctrl.run(UpdateElements([e.withCommon(style: st.copyWith(bold: b))])),
          ),
          FilterChip(
            label: Text(l.italic),
            selected: st.italic,
            onSelected: (b) =>
                ctrl.run(UpdateElements([e.withCommon(style: st.copyWith(italic: b))])),
          ),
        ],
      ),
      SegmentedButton<TextAlignment>(
        segments: const [
          ButtonSegment(value: TextAlignment.start, icon: Icon(Icons.format_align_left)),
          ButtonSegment(value: TextAlignment.center, icon: Icon(Icons.format_align_center)),
          ButtonSegment(value: TextAlignment.end, icon: Icon(Icons.format_align_right)),
        ],
        selected: {st.align},
        onSelectionChanged: (v) =>
            ctrl.run(UpdateElements([e.withCommon(style: st.copyWith(align: v.first))])),
      ),
    ],
    BarcodeElement() => [
      DropdownButtonFormField<BarcodeSymbology>(
        initialValue: e.symbology,
        decoration: InputDecoration(labelText: l.barcodeType),
        items: [
          for (final s in BarcodeSymbology.values)
            DropdownMenuItem(value: s, child: Text(s.name.toUpperCase())),
        ],
        onChanged: (s) {
          if (s == null) return;
          final next = e.copyWith(symbology: s);
          if (elementError(doc, next) != null) {
            ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(l.invalidBarcode)));
            return;
          }
          ctrl.run(UpdateElements([next]));
        },
      ),
      CommitField(
        label: l.barcodeData,
        value: e.data,
        textDirection: TextDirection.ltr,
        onCommit: (v) => apply(e.copyWith(data: v), l.invalidBarcode),
      ),
      SwitchListTile(
        contentPadding: EdgeInsets.zero,
        title: Text(l.showText),
        value: e.showText,
        onChanged: (v) => ctrl.run(UpdateElements([e.copyWith(showText: v)])),
      ),
      Text(l.barcodePreviewNote, style: Theme.of(context).textTheme.bodySmall),
    ],
    QrElement() => [
      CommitField(
        label: l.qrData,
        value: e.data,
        maxLines: 3,
        textDirection: TextDirection.ltr,
        onCommit: (v) => apply(e.copyWith(data: v), l.invalidValue),
      ),
      Text(l.barcodePreviewNote, style: Theme.of(context).textTheme.bodySmall),
    ],
    RectElement() => [
      MmField(
        label: l.cornerRadius,
        value: e.cornerRadius,
        min: 0,
        invalidText: l.invalidValue,
        onChanged: (v) => ctrl.run(UpdateElements([e.copyWith(cornerRadius: v)])),
      ),
    ],
    _ => const <Widget>[],
  };

  final bindable = e is TextElement || e is BarcodeElement || e is QrElement;
  return [...specific, ...style, if (bindable) ..._binding(context, l, doc, e, ctrl)];
}

List<Widget> _binding(
  BuildContext context,
  AppLocalizations l,
  LabelDocument doc,
  LabelElement e,
  EditorController ctrl,
) {
  final b = e.binding;
  String? setBinding(String field, String? format) {
    final f = field.trim();
    final fmt = (format ?? '').trim();
    if (fmt.isNotEmpty && FormatPipeline.tryParse(fmt) == null) return l.invalidFormat;
    final next = e.withCommon(
      binding: () => f.isEmpty ? null : DataBinding(field: f, format: fmt.isEmpty ? null : fmt),
    );
    if (elementError(doc, next) != null) return l.invalidValue;
    ctrl.run(UpdateElements([next]));
    return null;
  }

  return [
    const Divider(),
    Text(l.dataBinding, style: Theme.of(context).textTheme.labelLarge),
    CommitField(
      label: l.fieldName,
      value: b?.field ?? '',
      textDirection: TextDirection.ltr,
      onCommit: (v) => setBinding(v, b?.format),
    ),
    CommitField(
      label: l.format,
      value: b?.format ?? '',
      textDirection: TextDirection.ltr,
      onCommit: (v) => b == null ? l.fieldName : setBinding(b.field, v),
    ),
  ];
}
