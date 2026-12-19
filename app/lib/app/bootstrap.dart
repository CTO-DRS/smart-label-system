import 'dart:async';
import 'dart:io';

import 'package:drift/native.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:path/path.dart' as p;
import 'package:path_provider/path_provider.dart';
import 'package:sls_printing/sls_printing.dart' show JsonFileQueueStore;

import '../data/backup/file_store.dart';
import '../data/db/database.dart';
import '../data/repositories/asset_repository.dart';
import '../data/repositories/audit_repository.dart';
import '../data/repositories/design_repository.dart';
import '../data/repositories/settings_repository.dart';
import '../features/designs/design_service.dart';
import '../features/expiry/expiry_providers.dart';
import '../features/queue/application/queue_providers.dart';
import '../shared/logging/app_logger.dart';
import '../features/team/application/team_controller.dart';
import 'app.dart';
import 'app_settings.dart';
import 'providers.dart';
import 'router.dart';

/// Imports a `.slabel` given on the command line (Windows file association:
/// `SmartLabel.exe "<file>"`) and returns the new design id. Bad files are
/// logged and ignored so the app still starts.
Future<String?> openLaunchFile(AppDatabase db, List<String> args) async {
  final path = args.where((a) => a.toLowerCase().endsWith('.slabel')).firstOrNull;
  if (path == null) return null;
  try {
    final bytes = await File(path).readAsBytes();
    final audit = AuditRepository(db);
    return await DesignService(
      DesignRepository(db, audit),
      AssetRepository(db),
      null,
    ).importSlabel(bytes);
  } catch (e, st) {
    AppLogger.instance.error('could not open $path', e, st);
    return null;
  }
}

/// Opens the local database and file store, reads settings, starts the app.
Future<void> bootstrap([List<String> args = const []]) async {
  WidgetsFlutterBinding.ensureInitialized();
  FlutterError.onError = (d) {
    AppLogger.instance.error('flutter error', d.exception, d.stack);
    FlutterError.presentError(d);
  };
  final docs = await getApplicationDocumentsDirectory();
  final root = Directory(p.join(docs.path, 'SmartLabel'));
  await root.create(recursive: true);
  final db = AppDatabase(NativeDatabase.createInBackground(File(p.join(root.path, 'sls.sqlite'))));
  final settings = await loadAppSettings(SettingsRepository(db));
  final team = InitialTeam(
    directory: await SettingsRepository(db).read(TeamKeys.directory),
    approval: await SettingsRepository(db).read(TeamKeys.approval),
  );
  final opened = await openLaunchFile(db, args);
  AppLogger.instance.info('started; data folder ${root.path}');
  runApp(
    ProviderScope(
      overrides: [
        databaseProvider.overrideWithValue(db),
        fileStoreProvider.overrideWithValue(FileStore(root)),
        queueStoreProvider.overrideWithValue(
          JsonFileQueueStore(File(p.join(root.path, 'print_queue.json'))),
        ),
        initialSettingsProvider.overrideWithValue(settings),
        initialTeamProvider.overrideWithValue(team),
        if (opened != null) initialLocationProvider.overrideWithValue(Routes.editor(opened)),
      ],
      child: const SlsApp(),
    ),
  );
  // Expiry alerts: checked once per launch (no background scheduling).
  unawaited(launchExpiryCheck(db, settings.locale));
}
