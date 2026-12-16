import 'dart:io';
import 'dart:typed_data';

import 'package:path/path.dart' as p;

/// Writes exported files (backups, `.slabel`) into the app's folder and lists
/// them back. Writes are atomic: data goes to a temp file which is then
/// renamed, so a crash never leaves a truncated file under the final name.
class FileStore {
  FileStore(this.root);

  /// e.g. `<Documents>/SmartLabel`.
  final Directory root;

  Directory dir(String name) => Directory(p.join(root.path, name));

  Future<File> writeAtomic(String folder, String fileName, Uint8List bytes) async {
    if (fileName.contains('/') || fileName.contains('\\') || fileName.contains('..')) {
      throw ArgumentError.value(fileName, 'fileName');
    }
    final d = dir(folder);
    await d.create(recursive: true);
    final target = File(p.join(d.path, fileName));
    final tmp = File('${target.path}.tmp');
    await tmp.writeAsBytes(bytes, flush: true);
    return tmp.rename(target.path);
  }

  Future<List<File>> list(String folder, String extension) async {
    final d = dir(folder);
    if (!await d.exists()) return const [];
    final files = await d
        .list()
        .where((e) => e is File && e.path.endsWith(extension))
        .cast<File>()
        .toList();
    files.sort((a, b) => b.statSync().modified.compareTo(a.statSync().modified));
    return files;
  }

  /// A filesystem-safe name: keeps letters (incl. Arabic), digits, - and _.
  static String safeName(String input) {
    final s = input.trim().replaceAll(RegExp(r'[^\p{L}\p{N}_\-]+', unicode: true), '_');
    final t = s.replaceAll(RegExp(r'_+'), '_');
    if (t.isEmpty || t == '_') return 'label';
    return t.length > 60 ? t.substring(0, 60) : t;
  }

  static String timestamp(DateTime t) {
    String two(int v) => v.toString().padLeft(2, '0');
    return '${t.year}${two(t.month)}${two(t.day)}-${two(t.hour)}${two(t.minute)}${two(t.second)}';
  }
}
