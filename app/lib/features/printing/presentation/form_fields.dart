import 'package:flutter/material.dart';
import 'package:sls_core/sls_core.dart';

import '../../../designsystem/tokens.dart';
import '../../../shared/l10n/gen/app_localizations.dart';

String? requiredText(BuildContext context, String? v) =>
    (v == null || v.trim().isEmpty) ? AppLocalizations.of(context).required : null;

String? intText(BuildContext context, String? v) =>
    int.tryParse(normalizeDigits(v?.trim() ?? '')) == null
    ? AppLocalizations.of(context).invalidNumber
    : null;

String? mmText(BuildContext context, String? v) =>
    parseMm(v ?? '') == null ? AppLocalizations.of(context).invalidNumber : null;

/// Outlined text field with bottom spacing.
class LabeledField extends StatelessWidget {
  const LabeledField({
    super.key,
    required this.controller,
    required this.fieldKey,
    required this.label,
    this.validator,
  });

  final TextEditingController controller;
  final Key fieldKey;
  final String label;
  final String? Function(String?)? validator;

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.only(bottom: SlsSpace.md),
    child: TextFormField(
      key: fieldKey,
      controller: controller,
      decoration: InputDecoration(labelText: label, border: const OutlineInputBorder()),
      validator: validator,
      autovalidateMode: AutovalidateMode.onUserInteraction,
    ),
  );
}

/// A label followed by a control on one row.
class LabeledRow extends StatelessWidget {
  const LabeledRow({super.key, required this.label, required this.child});
  final String label;
  final Widget child;

  @override
  Widget build(BuildContext context) => Row(
    children: [
      Text(label),
      const SizedBox(width: SlsSpace.md),
      Flexible(child: child),
    ],
  );
}
