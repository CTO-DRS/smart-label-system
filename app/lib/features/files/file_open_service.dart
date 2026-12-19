import '../../shared/errors/friendly_error.dart';
import 'dart:io';
import 'dart:typed_data';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:path/path.dart' as p;
import 'package:sls_core/sls_core.dart';

import '../../app/router.dart';
import '../../shared/files/file_access.dart';
import '../../shared/l10n/gen/app_localizations.dart';
import '../data/application/data_import_service.dart';
import '../designs/design_service.dart';
import '../editor/application/editor_controller.dart';
import '../smart/application/smart_providers.dart';
import 'recent_files.dart';

/// What a file name opens as.
enum OpenKind { design, data, image, unsupported }

OpenKind openKindOf(String name) => switch (p.extension(name).toLowerCase()) {
  '.slabel' => OpenKind.design,
  '.csv' || '.tsv' || '.txt' || '.xlsx' || '.xls' || '.json' => OpenKind.data,
  '.png' || '.jpg' || '.jpeg' => OpenKind.image,
  _ => OpenKind.unsupported,
};

/// Opens files from Ctrl+O, drag and drop, and the recent files list:
/// `.slabel` → a new design in the editor; CSV/XLSX/XLS/JSON → a data
/// source; images → inserted into the open design.
class FileOpener {
  FileOpener(this.context, this.ref, {required this.location});
  final BuildContext context;
  final WidgetRef ref;

  /// Current route path (to know whether an editor is open).
  final String location;

  AppLocalizations get l => AppLocalizations.of(context);
  void _toast(String m) =>
      ScaffoldMessenger.maybeOf(context)?.showSnackBar(SnackBar(content: Text(m)));

  static const pickerExtensions = [
    'slabel',
    'csv',
    'tsv',
    'txt',
    'xlsx',
    'xls',
    'json',
    'png',
    'jpg',
    'jpeg',
  ];

  Future<void> pickAndOpen() async {
    try {
      final f = await ref
          .read(fileAccessProvider)
          .open(label: l.openFile, extensions: pickerExtensions);
      if (f != null) await openBytes(f.name, f.bytes, path: f.path);
    } on PickerUnavailable {
      if (context.mounted) context.go(Routes.data);
    } on Object catch (e) {
      _toast(friendlyError(l, e));
    }
  }

  Future<void> openPath(String path) async {
    final f = File(path);
    if (!await f.exists()) {
      _toast(l.recentFileMissing(p.basename(path)));
      await ref.read(recentFilesProvider.notifier).remove(path);
      return;
    }
    await openBytes(p.basename(path), await f.readAsBytes(), path: path);
  }

  Future<void> openBytes(String name, List<int> bytes, {String? path}) async {
    final kind = openKindOf(name);
    final recent = ref.read(recentFilesProvider.notifier);
    try {
      switch (kind) {
        case OpenKind.design:
          final id = await ref.read(designServiceProvider).importSlabel(bytes);
          if (path != null) await recent.add(path, name, RecentKind.design);
          _toast(l.importedDesign);
          if (context.mounted) context.go(Routes.editor(id));
        case OpenKind.data:
          final id = await ref.read(dataImportServiceProvider).importBytes(name, bytes);
          await ref.read(guidanceMemoryProvider.notifier).master('import');
          if (path != null) await recent.add(path, name, RecentKind.data);
          _toast(l.dataImportedNamed(p.basenameWithoutExtension(name)));
          if (context.mounted) context.go(Routes.dataSource(id));
        case OpenKind.image:
          await _insertImage(name, bytes);
        case OpenKind.unsupported:
          _toast(l.dropUnsupported(name));
      }
    } on Object catch (e) {
      _toast(friendlyError(l, e));
    }
  }

  Future<void> _insertImage(String name, List<int> bytes) async {
    final m = RegExp(r'^/editor/([^/?]+)').firstMatch(location);
    if (m == null) return _toast(l.dropImageNeedsEditor);
    if (bytes.length > SlabelPackage.maxAssetBytes) return _toast(l.imageTooLarge);
    final h = sniffImage(bytes);
    if (h == null) return _toast(l.imageUnsupported);
    await ref
        .read(editorControllerProvider(m[1]!).notifier)
        .addImage(LabelAsset(bytes: Uint8List.fromList(bytes), mime: h.mime), h.width, h.height);
    _toast(l.imageAdded);
  }
}
