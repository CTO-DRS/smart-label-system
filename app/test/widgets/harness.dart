import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_riverpod/misc.dart' show Override;
import 'package:flutter_test/flutter_test.dart';
import 'package:sls_app/app/app.dart';
import 'package:sls_app/app/app_settings.dart';
import 'package:sls_app/app/providers.dart';
import 'package:sls_app/data/db/database.dart';

import '../helpers.dart';

/// Pumps the full app on an in-memory database.
Future<AppDatabase> pumpApp(
  WidgetTester tester, {
  Size size = const Size(1400, 900),
  AppSettings settings = const AppSettings(),
  AppDatabase? db,
  List<Override> overrides = const [],
}) async {
  tester.view.physicalSize = size;
  tester.view.devicePixelRatio = 1;
  addTearDown(tester.view.reset);
  final database = db ?? memoryDb();
  await tester.pumpWidget(
    ProviderScope(
      overrides: [
        databaseProvider.overrideWithValue(database),
        initialSettingsProvider.overrideWithValue(settings),
        ...overrides,
      ],
      child: const SlsApp(),
    ),
  );
  await settle(tester);
  return database;
}

/// pumpAndSettle that tolerates drift's async work.
Future<void> settle(WidgetTester tester, [int frames = 12]) async {
  for (var i = 0; i < frames; i++) {
    await tester.runAsync(() => Future<void>.delayed(const Duration(milliseconds: 5)));
    await tester.pump(const Duration(milliseconds: 50));
  }
}

/// Lets the autosave debounce elapse and the DB write finish.
Future<void> waitAutosave(WidgetTester tester) async {
  await tester.pump(const Duration(milliseconds: 900));
  await settle(tester);
}

Future<void> disposeApp(WidgetTester tester, AppDatabase db) async {
  await tester.pumpWidget(const SizedBox());
  await settle(tester, 4);
  await tester.runAsync(db.close);
}

/// Scrolls the home page until [finder] is on screen.
Future<void> scrollHomeTo(WidgetTester tester, Finder finder) async {
  await tester.scrollUntilVisible(
    finder,
    200,
    scrollable: find
        .byWidgetPredicate((w) => w is Scrollable && w.axisDirection == AxisDirection.down)
        .first,
  );
  await settle(tester, 4);
}
