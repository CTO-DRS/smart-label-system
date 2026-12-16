import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:sls_import/sls_import.dart';

import '../../../app/router.dart';
import '../../../designsystem/tokens.dart';
import '../../../shared/l10n/gen/app_localizations.dart';
import '../application/data_import_service.dart';

/// Paste a table (tab-separated from Excel) or CSV text and import it. This
/// works on every platform without a file picker.
Future<void> pasteAndImport(BuildContext context, WidgetRef ref) async {
  final l = AppLocalizations.of(context);
  final text = TextEditingController();
  final name = TextEditingController(text: l.pasteData);
  final ok = await showDialog<bool>(
    context: context,
    builder: (ctx) => AlertDialog(
      title: Text(l.pasteData),
      content: SizedBox(
        width: 520,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            TextField(
              key: const Key('paste-name'),
              controller: name,
              decoration: InputDecoration(labelText: l.sourceName),
            ),
            const SizedBox(height: SlsSpace.md),
            TextField(
              key: const Key('paste-text'),
              controller: text,
              minLines: 6,
              maxLines: 12,
              decoration: InputDecoration(hintText: l.pasteHint),
            ),
          ],
        ),
      ),
      actions: [
        TextButton(onPressed: () => Navigator.pop(ctx, false), child: Text(l.cancel)),
        FilledButton(
          key: const Key('paste-ok'),
          onPressed: () => Navigator.pop(ctx, true),
          child: Text(l.importData),
        ),
      ],
    ),
  );
  final body = text.text;
  final title = name.text.trim().isEmpty ? l.pasteData : name.text.trim();
  text.dispose();
  name.dispose();
  if (ok != true || body.trim().isEmpty || !context.mounted) return;
  final messenger = ScaffoldMessenger.of(context);
  try {
    final id = await ref.read(dataImportServiceProvider).importText(body, title);
    if (context.mounted) context.go(Routes.dataSource(id));
  } on ImportException catch (e) {
    messenger.showSnackBar(SnackBar(content: Text(l.operationFailed(e.code))));
  }
}
