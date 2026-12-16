import 'dart:typed_data';

import 'package:sls_app/shared/files/file_access.dart';

/// Scripted file dialogs: [toOpen] is returned by the next open(); every
/// save() is recorded in [saved].
class FakeFileAccess implements FileAccess {
  PickedFile? toOpen;
  bool unavailable = false;
  final saved = <({String name, Uint8List bytes, String folder})>[];
  final opened = <List<String>>[];

  @override
  Future<PickedFile?> open({required String label, required List<String> extensions}) async {
    opened.add(extensions);
    if (unavailable) throw const PickerUnavailable('test');
    return toOpen;
  }

  @override
  Future<SavedFile?> save({
    required String suggestedName,
    required String label,
    required List<String> extensions,
    required Uint8List bytes,
    required String folder,
  }) async {
    saved.add((name: suggestedName, bytes: bytes, folder: folder));
    return SavedFile('/picked/$suggestedName', usedDialog: true);
  }
}
