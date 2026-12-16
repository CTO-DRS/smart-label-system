import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../data/backup/backup_service.dart';
import '../data/backup/file_store.dart';
import '../data/db/database.dart';
import '../data/repositories/asset_repository.dart';
import '../data/repositories/audit_repository.dart';
import '../data/repositories/design_repository.dart';
import '../data/repositories/settings_repository.dart';

/// Overridden in `bootstrap.dart` (real file DB) and in tests (in-memory).
final databaseProvider = Provider<AppDatabase>(
  (ref) => throw UnimplementedError('databaseProvider must be overridden'),
);

/// Overridden in `bootstrap.dart` with the documents folder; `null` in
/// tests that do not touch the filesystem.
final fileStoreProvider = Provider<FileStore?>((ref) => null);

final auditRepositoryProvider = Provider<AuditRepository>(
  (ref) => AuditRepository(ref.watch(databaseProvider)),
);

final designRepositoryProvider = Provider<DesignRepository>(
  (ref) => DesignRepository(ref.watch(databaseProvider), ref.watch(auditRepositoryProvider)),
);

final assetRepositoryProvider = Provider<AssetRepository>(
  (ref) => AssetRepository(ref.watch(databaseProvider)),
);

final settingsRepositoryProvider = Provider<SettingsRepository>(
  (ref) => SettingsRepository(ref.watch(databaseProvider)),
);

final backupServiceProvider = Provider<BackupService>(
  (ref) => BackupService(ref.watch(databaseProvider), ref.watch(auditRepositoryProvider)),
);
