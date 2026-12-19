import 'dart:convert';
import 'dart:io';

import 'package:flutter/foundation.dart' show immutable;

/// One uncaught error, already scrubbed (see `scrubCrashText`).
@immutable
class CrashReport {
  const CrashReport({
    required this.at,
    required this.source,
    required this.type,
    required this.message,
    required this.stack,
    required this.appVersion,
    required this.platform,
  });

  final DateTime at;

  /// flutter | platform | zone
  final String source;
  final String type, message, stack, appVersion, platform;

  /// Plain-text form for saving or copying (English labels: developers read it).
  String toText() =>
      'Smart Label System crash report\n'
      'time_utc: ${at.toUtc().toIso8601String()}\n'
      'app: $appVersion\nplatform: $platform\nsource: $source\n'
      'error: $type\nmessage: $message\n\nstack:\n$stack\n';

  Map<String, Object?> toJson() => {
    'at': at.toUtc().toIso8601String(),
    'source': source,
    'type': type,
    'message': message,
    'stack': stack,
    'app': appVersion,
    'platform': platform,
  };

  static CrashReport? fromJson(Object? j) {
    if (j is! Map) return null;
    final at = DateTime.tryParse('${j['at']}');
    if (at == null) return null;
    String s(String k) => j[k] is String ? j[k] as String : '';
    return CrashReport(
      at: at,
      source: s('source'),
      type: s('type'),
      message: s('message'),
      stack: s('stack'),
      appVersion: s('app'),
      platform: s('platform'),
    );
  }
}

/// The last [capacity] reports, newest first. Never leaves the device.
abstract class CrashStore {
  static const capacity = 20;
  List<CrashReport> load();
  void add(CrashReport r);
  void clear();
}

class MemoryCrashStore implements CrashStore {
  final List<CrashReport> _items = [];
  @override
  List<CrashReport> load() => List.unmodifiable(_items);
  @override
  void add(CrashReport r) {
    _items.insert(0, r);
    if (_items.length > CrashStore.capacity) _items.removeRange(CrashStore.capacity, _items.length);
  }

  @override
  void clear() => _items.clear();
}

/// `crash_reports.json` in the app data folder. Synchronous on purpose: a
/// crash handler may be the last code that runs. A damaged file reads as
/// empty and is replaced on the next report.
class FileCrashStore implements CrashStore {
  FileCrashStore(this.file);
  final File file;

  @override
  List<CrashReport> load() {
    try {
      if (!file.existsSync()) return const [];
      final j = jsonDecode(file.readAsStringSync());
      if (j is! List) return const [];
      return [for (final e in j) ?CrashReport.fromJson(e)].take(CrashStore.capacity).toList();
    } on Object {
      return const [];
    }
  }

  @override
  void add(CrashReport r) {
    final all = [r, ...load()].take(CrashStore.capacity);
    try {
      final tmp = File('${file.path}.tmp')
        ..writeAsStringSync(jsonEncode([for (final c in all) c.toJson()]), flush: true);
      tmp.renameSync(file.path);
    } on Object {
      // Never let crash reporting crash the app.
    }
  }

  @override
  void clear() {
    try {
      if (file.existsSync()) file.deleteSync();
    } on Object {
      // ignore
    }
  }
}
