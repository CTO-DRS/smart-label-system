import 'dart:io';

import 'package:file_selector/file_selector.dart' as fs;
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:path/path.dart' as p;
import 'package:sls_lan/sls_lan.dart';
import 'package:sls_team/sls_team.dart';

import '../../../app/providers.dart';
import '../../../data/repositories/audit_repository.dart';
import 'sync_service.dart';

final syncServiceProvider = Provider<SyncService>(
  (ref) => SyncService(ref.watch(databaseProvider), ref.watch(auditRepositoryProvider)),
);

/// Picks the shared folder (desktop). Tests override it.
final pickSyncFolderProvider = Provider<Future<String?> Function()>(
  (ref) =>
      () => fs.getDirectoryPath(),
);

/// Folder sync: writes this device's bundle into [folder] (temp file +
/// rename) and merges every other device's `*.slsync` there.
Future<({SyncOutcome? outcome, int files, List<String> bad})> syncFolder(
  SyncService s,
  String folder,
) async {
  final dir = Directory(folder);
  if (!await dir.exists()) throw FileSystemException('missing', folder);
  final mine = await s.bundle();
  final tmp = File(p.join(folder, '${mine.fileName}.tmp'));
  await tmp.writeAsBytes(mine.encode(), flush: true);
  await tmp.rename(p.join(folder, mine.fileName));
  final others = <SyncRecord>[];
  final bad = <String>[];
  var files = 0;
  await for (final f in dir.list()) {
    if (f is! File || !f.path.endsWith('.${SyncBundle.extension}')) continue;
    if (p.basename(f.path) == mine.fileName) continue;
    try {
      others.addAll(SyncBundle.decode(await f.readAsBytes(), SyncService.filter).records);
      files++;
    } on Object {
      bad.add(p.basename(f.path));
    }
  }
  final outcome = others.isEmpty ? null : await s.merge(others, from: 'folder');
  return (outcome: outcome, files: files, bad: bad);
}

/// The PC side of LAN sync: merges what a trusted phone sent and answers
/// with what the phone lacks. Writes are audited in the phone's name.
class LanSyncHost implements LanSyncDelegate {
  LanSyncHost(this._service);
  final SyncService Function(String device) _service;

  @override
  Future<List<Map<String, Object?>>> exchange(
    String device,
    List<Map<String, Object?>> records,
  ) async {
    final recs = [for (final r in records) SyncRecord.fromJson(r)];
    final out = await _service(device).merge(recs, from: 'lan:$device');
    return [for (final r in out.send) r.toJson()];
  }
}

/// Builds the host delegate (audit actor = the phone).
LanSyncHost lanSyncHost(Ref ref) => LanSyncHost(
  (device) => SyncService(
    ref.read(databaseProvider),
    AuditRepository(ref.read(databaseProvider), actor: 'lan:$device'),
  ),
);
