import '../../../shared/errors/friendly_error.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:sls_layout/sls_layout.dart';

import '../../../app/router.dart';
import '../../../shared/files/file_access.dart';
import '../../../shared/l10n/gen/app_localizations.dart';
import '../../designs/design_service.dart';
import '../../settings/application/backup_actions.dart';
import 'import_dialog.dart';
import 'new_label_dialog.dart';

/// UI flows triggered from the dashboard (each delegates to services).
class HomeActions {
  HomeActions(this.context, this.ref);
  final BuildContext context;
  final WidgetRef ref;

  AppLocalizations get l => AppLocalizations.of(context);

  void _toast(String m) => ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(m)));

  Future<void> newBlank() async {
    final spec = await showNewLabelDialog(context);
    if (spec == null || !context.mounted) return;
    final id = await ref
        .read(designServiceProvider)
        .createBlank(name: spec.name, width: spec.width, height: spec.height);
    if (context.mounted) context.go(Routes.editor(id));
  }

  Future<void> fromTemplate(LabelTemplate t) async {
    final ar = Localizations.localeOf(context).languageCode == 'ar';
    final id = await ref
        .read(designServiceProvider)
        .createFromTemplate(t, name: '${ar ? t.nameAr : t.nameEn} ${t.sizeLabel}');
    if (context.mounted) context.go(Routes.editor(id));
  }

  Future<void> importSlabel() async {
    final svc = ref.read(designServiceProvider);
    List<int>? bytes;
    try {
      final picked = await ref
          .read(fileAccessProvider)
          .open(label: l.slabelFiles, extensions: const ['slabel']);
      if (picked == null) return;
      bytes = picked.bytes;
    } on PickerUnavailable {
      // No native dialog on this platform: list the app folder instead.
      final files = await svc.importCandidates();
      if (!context.mounted) return;
      final file = await showImportDialog(context, files, ref);
      if (file == null) return;
      bytes = await file.readAsBytes();
    } catch (e) {
      _toast(friendlyError(l, e));
      return;
    }
    try {
      final id = await svc.importSlabel(bytes);
      _toast(l.importedDesign);
      if (context.mounted) context.go(Routes.editor(id));
    } catch (e) {
      _toast(friendlyError(l, e));
    }
  }

  Future<void> backup() => BackupActions(context, ref).export();

  Future<void> delete(String id) async {
    final svc = ref.read(designServiceProvider);
    await svc.delete(id);
    if (!context.mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(l.deletedDesign),
        action: SnackBarAction(label: l.undo, onPressed: () => svc.undelete(id)),
      ),
    );
  }
}
