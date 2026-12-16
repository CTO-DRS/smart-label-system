import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:path/path.dart' as p;

import '../../../app/providers.dart';
import '../../../shared/l10n/gen/app_localizations.dart';

/// Lists `.slabel` files found in the app's `imports/` and `exports/`
/// folders. Fallback for platforms without a native file picker.
Future<File?> showImportDialog(BuildContext context, List<File> files, WidgetRef ref) {
  final l = AppLocalizations.of(context);
  final root = ref.read(fileStoreProvider)?.dir('imports').path ?? '-';
  return showDialog<File>(
    context: context,
    builder: (c) => AlertDialog(
      title: Text(l.chooseFile),
      content: SizedBox(
        width: 420,
        child: files.isEmpty
            ? SelectableText(l.noSlabelFiles(root))
            : ListView(
                shrinkWrap: true,
                children: [
                  for (final f in files)
                    ListTile(
                      leading: const Icon(Icons.description_outlined),
                      title: Text(p.basename(f.path), textDirection: TextDirection.ltr),
                      onTap: () => Navigator.pop(c, f),
                    ),
                ],
              ),
      ),
      actions: [TextButton(onPressed: () => Navigator.pop(c), child: Text(l.cancel))],
    ),
  );
}
