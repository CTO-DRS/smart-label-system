import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../shared/l10n/gen/app_localizations.dart';
import '../application/printing_providers.dart';

/// Deletes a printer, returns to the list and offers «تراجع», which saves
/// the same setup (profile, verification) back.
Future<void> deletePrinterWithUndo(BuildContext context, WidgetRef ref, String id) async {
  final l = AppLocalizations.of(context);
  final repo = ref.read(printerRepositoryProvider);
  final messenger = ScaffoldMessenger.of(context);
  final old = await repo.get(id);
  await repo.delete(id);
  if (context.mounted) context.go('/printers');
  if (old == null) return;
  messenger.showSnackBar(
    SnackBar(
      content: Text(l.deletedPrinter(old.info.displayName)),
      action: SnackBarAction(label: l.undo, onPressed: () => repo.save(old)),
    ),
  );
}
