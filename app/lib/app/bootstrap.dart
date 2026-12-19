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
import '../shared/crash/crash_reporter.dart';
import '../shared/crash/crash_store.dart';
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
/// Everything runs in a guarded zone so uncaught async errors reach the
/// local crash log (ADR 0019).
Future<void> bootstrap([List<String> args = const []]) {
  CrashReporter? reporter;
  final started = Completer<void>();
  runZonedGuarded(
    () async {
      reporter = await _start(args);
      if (!started.isCompleted) started.complete();
    },
    (e, st) {
      AppLogger.instance.error('uncaught (zone)', e, st);
      reporter?.record(e, st, source: 'zone');
      if (!started.isCompleted) started.complete();
    },
  );
  return started.future;
}

Future<CrashReporter> _start(List<String> args) async {
  WidgetsFlutterBinding.ensureInitialized();
  final docs = await getApplicationDocumentsDirectory();
  final root = Directory(p.join(docs.path, 'SmartLabel'));
  await root.create(recursive: true);
  final crash = CrashReporter(FileCrashStore(File(p.join(root.path, 'crash_reports.json'))))
    ..install();
  final db = AppDatabase(NativeDatabase.createInBackground(File(p.join(root.path, 'sls.sqlite'))));
  crash.enabled = await SettingsRepository(db).readBool(CrashReporter.settingsKey) ?? true;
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
        crashReporterProvider.overrideWithValue(crash),
        initialTeamProvider.overrideWithValue(team),
        if (opened != null) initialLocationProvider.overrideWithValue(Routes.editor(opened)),
      ],
      child: const SlsApp(),
    ),
  );
  // Expiry alerts: checked once per launch (no background scheduling).
  unawaited(launchExpiryCheck(db, settings.locale));
  return crash;
}
