import 'dart:io';

import 'package:file_selector/file_selector.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:path/path.dart' as p;

import '../../app/providers.dart';
import '../../data/backup/file_store.dart';

/// A file the user picked: its name (for type detection) and its bytes.
class PickedFile {
  const PickedFile(this.name, this.bytes, {this.path});
  final String name;
  final Uint8List bytes;
  final String? path;
}

/// Where an exported file went.
class SavedFile {
  const SavedFile(this.path, {required this.usedDialog});
  final String path;

  /// false when the platform has no save dialog (Android) and the file was
  /// written to the app folder instead.
  final bool usedDialog;
}

/// Thrown when the platform has no native picker; callers fall back to the
/// app-folder lists.
class PickerUnavailable implements Exception {
  const PickerUnavailable(this.cause);
  final Object cause;
  @override
  String toString() => 'PickerUnavailable($cause)';
}

/// Native open/save dialogs (Windows: system dialogs; Android: the system
/// document picker for open, app folder for save). Overridden in tests.
abstract class FileAccess {
  /// `null` when the user cancelled.
  Future<PickedFile?> open({required String label, required List<String> extensions});

  /// `null` when the user cancelled. [folder] is the app sub-folder used when
  /// no save dialog exists.
  Future<SavedFile?> save({
    required String suggestedName,
    required String label,
    required List<String> extensions,
    required Uint8List bytes,
    required String folder,
  });
}

/// Maximum size read from a picked file (protects memory; imports have
/// their own, smaller limits).
const int maxPickedBytes = 64 * 1024 * 1024;

class NativeFileAccess implements FileAccess {
  NativeFileAccess(this._store, {bool? android}) : _android = android ?? Platform.isAndroid;
  final FileStore? _store;
  final bool _android;

  // Android's picker filters by MIME type and knows no `.slabel`; accept all
  // there and let the decoders validate the content.
  XTypeGroup _group(String label, List<String> ext) =>
      _android ? XTypeGroup(label: label) : XTypeGroup(label: label, extensions: ext);

  @override
  Future<PickedFile?> open({required String label, required List<String> extensions}) async {
    XFile? f;
    try {
      f = await openFile(acceptedTypeGroups: [_group(label, extensions)]);
    } on UnimplementedError catch (e) {
      throw PickerUnavailable(e);
    } on MissingPluginException catch (e) {
      throw PickerUnavailable(e);
    }
    if (f == null) return null;
    final size = await f.length();
    if (size > maxPickedBytes) throw const FileSystemException('file too large');
    return PickedFile(f.name, await f.readAsBytes(), path: f.path);
  }

  @override
  Future<SavedFile?> save({
    required String suggestedName,
    required String label,
    required List<String> extensions,
    required Uint8List bytes,
    required String folder,
  }) async {
    if (!_android) {
      try {
        final loc = await getSaveLocation(
          suggestedName: suggestedName,
          acceptedTypeGroups: [XTypeGroup(label: label, extensions: extensions)],
        );
        if (loc == null) return null;
        var path = loc.path;
        if (p.extension(path).isEmpty && extensions.isNotEmpty) path = '$path.${extensions.first}';
        final tmp = File('$path.tmp');
        await tmp.writeAsBytes(bytes, flush: true);
        await tmp.rename(path);
        return SavedFile(path, usedDialog: true);
      } on UnimplementedError {
        // fall through to the app folder
      } on MissingPluginException {
        // fall through to the app folder
      }
    }
    final store = _store;
    if (store == null) throw StateError('file store unavailable');
    final f = await store.writeAtomic(folder, suggestedName, bytes);
    return SavedFile(f.path, usedDialog: false);
  }
}

final fileAccessProvider = Provider<FileAccess>(
  (ref) => NativeFileAccess(ref.watch(fileStoreProvider)),
);
