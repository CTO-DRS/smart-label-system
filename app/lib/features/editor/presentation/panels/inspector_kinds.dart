import 'package:flutter/material.dart';
import 'package:sls_core/sls_core.dart';
import 'package:sls_layout/sls_layout.dart';

import '../../../../shared/l10n/gen/app_localizations.dart';
import '../../application/editor_controller.dart';
import 'binding_editor.dart';
import 'fields.dart';
import 'scan_barcode_button.dart';

/// Sample GS1 element string used when a QR element is switched to GS1
/// DataMatrix and its data is not one (GTIN from GS1's own examples).
const gs1SampleData = '(01)09501101530003';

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
      SwitchListTile(
        key: Key('required-${e.id}'),
        contentPadding: EdgeInsets.zero,
        title: Text(l.requiredField),
        subtitle: Text(l.requiredFieldHint),
        value: e.required,
        onChanged: (v) => ctrl.run(UpdateElements([e.copyWith(required: v)])),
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
      ScanBarcodeButton(element: e, ctrl: ctrl),
      SwitchListTile(
        contentPadding: EdgeInsets.zero,
        title: Text(l.showText),
        value: e.showText,
        onChanged: (v) => ctrl.run(UpdateElements([e.copyWith(showText: v)])),
      ),
      Text(l.barcodePreviewNote, style: Theme.of(context).textTheme.bodySmall),
    ],
    QrElement() => [
      SegmentedButton<MatrixSymbology>(
        key: const Key('matrix-symbology'),
        segments: [
          ButtonSegment(value: MatrixSymbology.qr, label: Text(l.matrixQr)),
          ButtonSegment(value: MatrixSymbology.gs1DataMatrix, label: Text(l.matrixGs1Dm)),
        ],
        selected: {e.symbology},
        onSelectionChanged: (v) {
          var next = e.copyWith(symbology: v.first);
          // Data that is not a GS1 element string gets a valid sample to edit.
          if (elementError(doc, next) != null && v.first == MatrixSymbology.gs1DataMatrix) {
            next = next.copyWith(data: gs1SampleData);
          }
          apply(next, l.invalidValue);
        },
      ),
      if (e.symbology == MatrixSymbology.gs1DataMatrix)
        Text(l.matrixGs1Note, style: Theme.of(context).textTheme.bodySmall),
      CommitField(
        label: e.symbology == MatrixSymbology.qr ? l.qrData : l.gs1Data,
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
  return [
    ...specific,
    ...style,
    if (bindable) ...[const Divider(), BindingEditor(doc: doc, element: e, ctrl: ctrl)],
  ];
}
