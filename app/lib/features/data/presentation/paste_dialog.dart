import '../../../shared/errors/friendly_error.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:sls_import/sls_import.dart';

import '../../smart/application/smart_providers.dart';
import '../../../app/router.dart';
import '../../../designsystem/tokens.dart';
import '../../../shared/l10n/gen/app_localizations.dart';
import '../application/data_import_service.dart';

/// Paste a table (tab-separated from Excel) or CSV text and import it. This
/// works on every platform without a file picker.
Future<void> pasteAndImport(BuildContext context, WidgetRef ref) async {
  final l = AppLocalizations.of(context);
  final r = await showDialog<(String, String)>(
    context: context,
    builder: (_) => const _PasteDialog(),
  );
  if (r == null || r.$2.trim().isEmpty || !context.mounted) return;
  final title = r.$1.trim().isEmpty ? l.pasteData : r.$1.trim();
  final messenger = ScaffoldMessenger.of(context);
  try {
    final id = await ref.read(dataImportServiceProvider).importText(r.$2, title);
    ref.read(guidanceMemoryProvider.notifier).master('import');
    if (context.mounted) context.go(Routes.dataSource(id));
  } on ImportException catch (e) {
    messenger.showSnackBar(SnackBar(content: Text(friendlyError(l, e))));
  }
}

/// Owns its controllers so they outlive the closing animation.
class _PasteDialog extends StatefulWidget {
  const _PasteDialog();
  @override
  State<_PasteDialog> createState() => _PasteDialogState();
}

class _PasteDialogState extends State<_PasteDialog> {
  final _text = TextEditingController();
  late final _name = TextEditingController(text: AppLocalizations.of(context).pasteData);

  @override
  void dispose() {
    _text.dispose();
    _name.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    return AlertDialog(
      title: Text(l.pasteData),
      content: SizedBox(
        width: 520,
        child: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              TextField(
                key: const Key('paste-name'),
                controller: _name,
                decoration: InputDecoration(labelText: l.sourceName),
              ),
              const SizedBox(height: SlsSpace.md),
              TextField(
                key: const Key('paste-text'),
                controller: _text,
                minLines: 6,
                maxLines: 12,
                decoration: InputDecoration(hintText: l.pasteHint),
              ),
            ],
          ),
        ),
      ),
      actions: [
        TextButton(onPressed: () => Navigator.pop(context), child: Text(l.cancel)),
        FilledButton(
          key: const Key('paste-ok'),
          onPressed: () => Navigator.pop(context, (_name.text, _text.text)),
          child: Text(l.importData),
        ),
      ],
    );
  }
}
