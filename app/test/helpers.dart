import 'package:drift/drift.dart';
import 'package:drift/native.dart';
import 'package:sls_app/data/db/database.dart';

/// Fresh in-memory database for each test.
AppDatabase memoryDb() =>
    AppDatabase(DatabaseConnection(NativeDatabase.memory(), closeStreamsSynchronously: true));

/// Deterministic clock that advances one second per call.
DateTime Function() steppingClock([DateTime? start]) {
  var t = start ?? DateTime.utc(2026, 12, 16, 10);
  return () => t = t.add(const Duration(seconds: 1));
}
