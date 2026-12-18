import 'dart:convert';
import 'dart:io';

import 'queue_job.dart';

/// Where queued jobs live between app runs.
abstract interface class QueueStore {
  Future<List<QueueJob>> load();

  /// Writes every job; called after each state change, so it stays small
  /// (jobs keep a spec, never label data).
  Future<void> saveAll(List<QueueJob> jobs);
}

/// In memory only (tests, previews).
class MemoryQueueStore implements QueueStore {
  MemoryQueueStore([List<QueueJob> jobs = const []]) : _json = _encode(jobs);
  String _json;

  /// The last saved JSON, as a file store would hold it.
  String get json => _json;

  static String _encode(List<QueueJob> jobs) => jsonEncode([for (final j in jobs) j.toJson()]);

  @override
  Future<List<QueueJob>> load() async => _decode(_json);

  @override
  Future<void> saveAll(List<QueueJob> jobs) async => _json = _encode(jobs);
}

/// One JSON file, replaced atomically (write a temp file, then rename), so
/// a crash mid-save leaves the previous queue intact.
class JsonFileQueueStore implements QueueStore {
  JsonFileQueueStore(this.file);
  final File file;

  @override
  Future<List<QueueJob>> load() async {
    if (!await file.exists()) return [];
    try {
      return _decode(await file.readAsString());
    } on FormatException {
      return [];
    }
  }

  @override
  Future<void> saveAll(List<QueueJob> jobs) async {
    await file.parent.create(recursive: true);
    final tmp = File('${file.path}.tmp');
    await tmp.writeAsString(MemoryQueueStore._encode(jobs), flush: true);
    await tmp.rename(file.path);
  }
}

List<QueueJob> _decode(String s) {
  final list = jsonDecode(s);
  if (list is! List) return [];
  final out = <QueueJob>[];
  for (final j in list) {
    if (j is! Map) continue;
    try {
      out.add(QueueJob.fromJson(j.cast<String, Object?>()));
    } on Object {
      // A damaged entry is dropped; the rest of the queue still loads.
    }
  }
  return out;
}
