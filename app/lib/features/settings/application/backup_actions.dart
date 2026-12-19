import '../../../shared/errors/friendly_error.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:path/path.dart' as p;

import '../../../app/providers.dart';
import '../../../data/backup/file_store.dart';
import '../../../shared/files/file_access.dart';
import '../../../shared/l10n/gen/app_localizations.dart';

/// Backup export/restore flows (UI glue over [BackupService] + [FileStore]).
class BackupActions {
  BackupActions(this.context, this.ref);
  final BuildContext context;
  final WidgetRef ref;

  AppLocalizations get l => AppLocalizations.of(context);
  void _toast(String m) => ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(m)));

  Future<void> export() async {
    try {
      final bytes = await ref.read(backupServiceProvider).export();
      final saved = await ref
          .read(fileAccessProvider)
          .save(
            suggestedName: 'sls-${FileStore.timestamp(DateTime.now())}.slbackup',
            label: l.backupFiles,
            extensions: const ['slbackup'],
            bytes: bytes,
            folder: 'backups',
          );
      if (saved != null && context.mounted) _toast(l.exportedTo(saved.path));
    } catch (e) {
      if (context.mounted) _toast(friendlyError(l, e));
    }
  }

  Future<void> restore() async {
    try {
      final picked = await ref
          .read(fileAccessProvider)
          .open(label: l.backupFiles, extensions: const ['slbackup']);
      if (picked != null) await _restoreBytes(picked.bytes);
    } on PickerUnavailable {
      await _restoreFromFolder();
    } catch (e) {
      if (context.mounted) _toast(friendlyError(l, e));
    }
  }

  Future<void> _restoreFromFolder() async {
    final files = ref.read(fileStoreProvider);
    if (files == null) return;
    final list = await files.list('backups', '.slbackup');
    if (!context.mounted) return;
    final chosen = await showDialog<String>(
      context: context,
      builder: (c) => AlertDialog(
        title: Text(l.restoreBackup),
        content: SizedBox(
          width: 420,
          child: list.isEmpty
              ? SelectableText('${l.noBackups}\n${files.dir('backups').path}')
              : ListView(
                  shrinkWrap: true,
                  children: [
                    for (final f in list)
                      ListTile(
                        leading: const Icon(Icons.inventory_2_outlined),
                        title: Text(p.basename(f.path), textDirection: TextDirection.ltr),
                        onTap: () => Navigator.pop(c, f.path),
                      ),
                  ],
                ),
        ),
        actions: [TextButton(onPressed: () => Navigator.pop(c), child: Text(l.cancel))],
      ),
    );
    if (chosen == null || !context.mounted) return;
    await _restoreBytes(await list.firstWhere((f) => f.path == chosen).readAsBytes());
  }

  Future<void> _restoreBytes(List<int> bytes) async {
    if (!context.mounted) return;
    final svc = ref.read(backupServiceProvider);
    try {
      final summary = svc.inspect(bytes);
      if (!context.mounted) return;
      final ok = await showDialog<bool>(
        context: context,
        builder: (c) => AlertDialog(
          content: Text(l.restoreConfirm(summary.designs)),
          actions: [
            TextButton(onPressed: () => Navigator.pop(c, false), child: Text(l.cancel)),
            FilledButton(onPressed: () => Navigator.pop(c, true), child: Text(l.ok)),
          ],
        ),
      );
      if (ok != true) return;
      await svc.restore(bytes);
      if (context.mounted) _toast(l.restoreDone);
    } catch (e) {
      if (context.mounted) _toast(friendlyError(l, e));
    }
  }
}
