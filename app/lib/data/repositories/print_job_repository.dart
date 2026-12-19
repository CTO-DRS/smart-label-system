import 'dart:convert';

import 'package:drift/drift.dart';
import 'package:sls_printing/sls_printing.dart';

import '../db/database.dart' hide PrinterProfile;
import 'audit_repository.dart';

/// One row of the print log as the UI shows it.
class PrintJobView {
  const PrintJobView({
    required this.id,
    required this.designId,
    required this.designName,
    required this.revisionNo,
    required this.printerId,
    required this.copies,
    required this.status,
    this.path,
    this.error,
    required this.createdAt,
    required this.profile,
  });

  final String id, designId, designName;
  final int revisionNo, copies;
  final String? printerId, path, error;
  final PrintStatus status;
  final DateTime createdAt;

  /// Profile exactly as used, so a reprint is identical.
  final PrinterProfile profile;
}

/// Writes the print log (`print_jobs`) and mirrors each job in the audit log.
class PrintJobRepository {
  PrintJobRepository(this._db, this._audit, {DateTime Function()? clock})
    : _now = clock ?? DateTime.now;

  final AppDatabase _db;
  final AuditRepository _audit;
  final DateTime Function() _now;

  Future<void> start({
    required String id,
    required String designId,
    required int revisionNo,
    required String printerId,
    required PrinterProfile profile,
    required int copies,
    String? sourceId,
    int recordCount = 1,
  }) async {
    await _db
        .into(_db.printJobs)
        .insert(
          PrintJobsCompanion.insert(
            id: id,
            designId: designId,
            revisionNo: revisionNo,
            printerId: Value(printerId),
            profileSnapshotJson: jsonEncode(profile.toJson()),
            sourceId: Value(sourceId),
            recordCount: recordCount,
            copies: copies,
            status: PrintStatus.sending.name,
            createdAt: _now(),
          ),
        );
  }

  Future<void> finish(
    String id, {
    required PrintStatus status,
    PrintPath? path,
    String? payloadSha256,
    String? error,
  }) async {
    await (_db.update(_db.printJobs)..where((t) => t.id.equals(id))).write(
      PrintJobsCompanion(
        status: Value(status.name),
        pathUsed: Value(path?.name),
        payloadSha256: Value(payloadSha256),
        error: Value(error),
        finishedAt: Value(_now()),
      ),
    );
    // Who printed what: the actor is the signed-in user (ADR 0018).
    final job = await (_db.select(_db.printJobs)..where((t) => t.id.equals(id))).getSingleOrNull();
    final design = job == null
        ? null
        : await (_db.select(
            _db.designs,
          )..where((d) => d.id.equals(job.designId))).getSingleOrNull();
    await _audit.append('print.${status.name}', 'print_job', id, {
      'design': ?job?.designId,
      'name': ?design?.name,
      'records': ?job?.recordCount,
      'copies': ?job?.copies,
      'path': ?path?.name,
      'error': ?error,
    });
  }

  /// Links a batch job to the data records it printed (`print_job_items`).
  Future<void> addItems(String jobId, Iterable<int> recordIds, String status) => _db.batch((b) {
    b.insertAll(_db.printJobItems, [
      for (final r in recordIds)
        PrintJobItemsCompanion.insert(jobId: jobId, recordId: Value(r), status: status),
    ]);
  });

  Stream<List<PrintJobView>> watchRecent({int limit = 100}) {
    final q =
        _db.select(_db.printJobs).join([
            innerJoin(_db.designs, _db.designs.id.equalsExp(_db.printJobs.designId)),
          ])
          ..orderBy([OrderingTerm.desc(_db.printJobs.createdAt)])
          ..limit(limit);
    return q.watch().map(
      (rows) => [
        for (final r in rows) _view(r.readTable(_db.printJobs), r.readTable(_db.designs).name),
      ],
    );
  }

  static PrintJobView _view(PrintJob j, String designName) => PrintJobView(
    id: j.id,
    designId: j.designId,
    designName: designName,
    revisionNo: j.revisionNo,
    printerId: j.printerId,
    copies: j.copies,
    status: PrintStatus.values.byName(j.status),
    path: j.pathUsed,
    error: j.error,
    createdAt: j.createdAt,
    profile: PrinterProfile.fromJson(
      (jsonDecode(j.profileSnapshotJson) as Map).cast<String, Object?>(),
    ),
  );
}
