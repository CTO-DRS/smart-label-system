import 'dart:io';

import 'package:drift/native.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:path/path.dart' as p;
import 'package:path_provider/path_provider.dart';

import '../data/backup/file_store.dart';
import '../data/db/database.dart';
import '../data/repositories/settings_repository.dart';
import '../shared/logging/app_logger.dart';
import 'app.dart';
import 'app_settings.dart';
import 'providers.dart';

/// Opens the local database and file store, reads settings, starts the app.
Future<void> bootstrap() async {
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
  AppLogger.instance.info('started; data folder ${root.path}');
  runApp(
    ProviderScope(
      overrides: [
        databaseProvider.overrideWithValue(db),
        fileStoreProvider.overrideWithValue(FileStore(root)),
        initialSettingsProvider.overrideWithValue(settings),
      ],
      child: const SlsApp(),
    ),
  );
}
