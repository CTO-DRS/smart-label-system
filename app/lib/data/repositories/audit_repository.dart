import 'dart:convert';

import 'package:drift/drift.dart';

import '../db/database.dart';

/// Who the audit log names: the signed-in user when roles are on
/// (ADR 0018), else [single]. Set by the team controller.
abstract final class AuditActor {
  static const single = 'local_user';
  static String current = single;
}

/// Writes to the append-only audit log. Rows can never be updated or
/// deleted (enforced by SQLite triggers).
class AuditRepository {
  AuditRepository(this._db, {DateTime Function()? clock, String? actor})
    : _now = clock ?? DateTime.now,
      _actor = actor;

  final AppDatabase _db;
  final DateTime Function() _now;
  final String? _actor;

  /// A fixed actor (LAN jobs name the phone), else the signed-in user.
  String get actor => _actor ?? AuditActor.current;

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

  Future<List<AuditLogData>> recent({int limit = 100, String? actionPrefix}) {
    final q = _db.select(_db.auditLog)
      ..orderBy([(a) => OrderingTerm.desc(a.id)])
      ..limit(limit);
    if (actionPrefix != null) q.where((a) => a.action.like('$actionPrefix%'));
    return q.get();
  }
}
