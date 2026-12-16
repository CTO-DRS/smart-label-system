import 'dart:convert';

import 'package:drift/drift.dart';

import '../db/database.dart';

/// Writes to the append-only audit log. Rows can never be updated or
/// deleted (enforced by SQLite triggers).
class AuditRepository {
  AuditRepository(this._db, {DateTime Function()? clock, this.actor = 'local_user'})
    : _now = clock ?? DateTime.now;

  final AppDatabase _db;
  final DateTime Function() _now;
  final String actor;

  Future<void> append(
    String action,
    String entity, [
    String? entityId,
    Map<String, Object?> details = const {},
  ]) => _db
      .into(_db.auditLog)
      .insert(
        AuditLogCompanion.insert(
          at: _now(),
          actor: actor,
          action: action,
          entity: entity,
          entityId: Value(entityId),
          detailsJson: Value(jsonEncode(details)),
        ),
      );

  Future<List<AuditLogData>> recent({int limit = 100}) =>
      (_db.select(_db.auditLog)
            ..orderBy([(a) => OrderingTerm.desc(a.id)])
            ..limit(limit))
          .get();
}
