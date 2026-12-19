import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:sls_app/app/app_settings.dart';
import 'package:sls_app/shared/crash/crash_reporter.dart';
import 'package:sls_app/shared/crash/crash_store.dart';

import '../golden/golden_support.dart';
import '../widgets/harness.dart';
import 'screenshots_test.dart' show dir, shoot;

/// v0.5.0 chunk F renders (Arabic): accessibility settings in high
/// contrast at 200% text, and the local crash reports screen. Runs only
/// with SLS_SHOTS_DIR.
void main() {
  setUpAll(loadAppFonts);
  const phone = Size(412, 915);
  final skip = dir == null;

  testWidgets('Accessibility: high contrast + large text', (t) async {
    await shoot(
      t,
      'v050_a11y',
      phone,
      path: '/settings',
      settings: const AppSettings(highContrast: true, textScale: 2.0),
      before: () async {
        await t.scrollUntilVisible(
          find.byKey(const Key('a11y-high-contrast')),
          200,
          scrollable: find.byType(Scrollable).first,
        );
        await t.drag(find.byType(Scrollable).first, const Offset(0, 80));
        await settle(t, 4);
      },
    );
  }, skip: skip);

  testWidgets('Crash reports', (t) async {
    final rep = CrashReporter(
      MemoryCrashStore(),
      platform: 'android 14',
      clock: () => DateTime(2026, 12, 19, 9, 41),
    );
    rep.record(
      StateError('no element for "حليب طازج" at C:\\Users\\Sara\\a.csv 192.168.1.50:9100'),
      StackTrace.fromString(
        '#0      BatchController.next (package:sls_app/features/batch/application/batch_controller.dart:131:7)\n'
        '#1      QueueEngine._run (package:sls_printing/src/queue/queue_engine.dart:212:18)\n'
        '#2      _rootRunUnary (dart:async/zone.dart:1538:47)',
      ),
      source: 'zone',
    );
    final rep2 = CrashReporter(
      rep.store,
      platform: 'windows 11',
      clock: () => DateTime(2026, 12, 18, 16, 5),
    );
    rep2.record(const FormatException('bad cell'), StackTrace.empty, source: 'flutter');
    await shoot(
      t,
      'v050_crash',
      phone,
      path: '/settings/crashes',
      overrides: [crashReporterProvider.overrideWithValue(rep)],
      before: () async {
        await t.tap(find.byKey(const Key('crash-1')));
        await settle(t, 12);
      },
    );
  }, skip: skip);
}
