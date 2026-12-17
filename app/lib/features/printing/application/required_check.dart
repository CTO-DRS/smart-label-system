import 'package:flutter/material.dart';
import 'package:sls_assistant/sls_assistant.dart';
import 'package:sls_core/sls_core.dart';

import '../../../shared/l10n/gen/app_localizations.dart';

/// Display names of the required text boxes that are empty (element name,
/// bound field, or «نص N»).
List<String> missingRequired(LabelDocument doc, {Map<String, Object?> record = const {}}) => [
  for (final (i, t) in emptyRequired(doc, record: record).indexed)
    t.name ?? t.binding?.field ?? '${i + 1}',
];

/// Shows a friendly message and returns false when a required field of
/// [doc] is empty; true when printing may go ahead.
Future<bool> ensureRequiredFilled(BuildContext context, LabelDocument doc) async {
  final missing = missingRequired(doc);
  if (missing.isEmpty) return true;
  await _explain(context, AppLocalizations.of(context).requiredEmptyBlock(missing.join('، ')));
  return false;
}

/// Batch variant: counts the records that leave a required field empty.
Future<bool> ensureRecordsFilled(
  BuildContext context,
  LabelDocument doc,
  List<Map<String, Object?>> records,
) async {
  final names = <String>{};
  var bad = 0;
  for (final r in records) {
    final m = missingRequired(doc, record: r);
    if (m.isNotEmpty) {
      bad++;
      names.addAll(m);
    }
  }
  if (bad == 0) return true;
  await _explain(context, AppLocalizations.of(context).requiredEmptyBatch(bad, names.join('، ')));
  return false;
}

Future<void> _explain(BuildContext context, String message) => showDialog<void>(
  context: context,
  builder: (ctx) => AlertDialog(
    key: const Key('required-block'),
    icon: const Icon(Icons.edit_note_rounded),
    title: Text(AppLocalizations.of(ctx).requiredField),
    content: Text(message),
    actions: [
      FilledButton(onPressed: () => Navigator.pop(ctx), child: Text(AppLocalizations.of(ctx).ok)),
    ],
  ),
);
