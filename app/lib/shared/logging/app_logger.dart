import 'dart:developer' as dev;

enum LogLevel { debug, info, warning, error }

class LogEntry {
  LogEntry(this.level, this.message, [this.error]) : at = DateTime.now();
  final DateTime at;
  final LogLevel level;
  final String message;
  final Object? error;

  @override
  String toString() =>
      '${at.toIso8601String()} ${level.name.toUpperCase()} $message${error == null ? '' : ' | $error'}';
}

/// Minimal local logger: forwards to `dart:developer` and keeps the last
/// [capacity] entries in memory for the diagnostics screen. Never sends data
/// anywhere.
class AppLogger {
  AppLogger._();
  static final AppLogger instance = AppLogger._();

  static const int capacity = 500;
  final List<LogEntry> _entries = [];

  List<LogEntry> get entries => List.unmodifiable(_entries);

  void _add(LogEntry e, [StackTrace? st]) {
    _entries.add(e);
    if (_entries.length > capacity) _entries.removeAt(0);
    dev.log(
      e.message,
      name: 'sls',
      level: 500 + e.level.index * 200,
      error: e.error,
      stackTrace: st,
    );
  }

  void debug(String m) => _add(LogEntry(LogLevel.debug, m));
  void info(String m) => _add(LogEntry(LogLevel.info, m));
  void warning(String m, [Object? e]) => _add(LogEntry(LogLevel.warning, m, e));
  void error(String m, [Object? e, StackTrace? st]) => _add(LogEntry(LogLevel.error, m, e), st);
}
