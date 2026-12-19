import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:sls_app/app/app.dart';
import 'package:sls_app/app/app_settings.dart';
import 'package:sls_app/app/router.dart';

import '../screenshots/screenshots_test.dart' show seed;
import '../widgets/harness.dart';

/// Key screens at 200% text (the cap) on a phone and a desktop window, in
/// Arabic: no overflow or layout error may be reported.
void main() {
  const screens = {
    'home': '/',
    'library': '/library',
    'print': '/print/d1',
    'wizard': '/create',
    'settings': '/settings',
  };
  const sizes = {'phone': Size(412, 915), 'desktop': Size(1280, 800)};

  for (final hc in [false, true]) {
    sizes.forEach((sizeName, size) {
      testWidgets('textScaler 2.0, $sizeName${hc ? ', high contrast' : ''}', (t) async {
        final (db, _) = (await t.runAsync(seed))!;
        await pumpApp(
          t,
          db: db,
          size: size,
          settings: AppSettings(textScale: 2.0, highContrast: hc),
        );
        final router = ProviderScope.containerOf(
          t.element(find.byType(SlsApp)),
        ).read(routerProvider);
        final problems = <String>[];
        for (final e in screens.entries) {
          router.go(e.value);
          for (var i = 0; i < 3; i++) {
            await settle(t);
          }
          final ctx = t.element(find.byType(Navigator).first);
          expect(MediaQuery.textScalerOf(ctx).scale(10), 20, reason: e.key);
          // Scroll through the whole screen so lazily built rows are laid out.
          final scroll = find.byWidgetPredicate(
            (w) => w is Scrollable && w.axisDirection == AxisDirection.down,
          );
          for (var i = 0; i < 8 && scroll.evaluate().isNotEmpty; i++) {
            await t.drag(scroll.first, const Offset(0, -500), warnIfMissed: false);
            await settle(t, 3);
          }
          Object? ex;
          while ((ex = t.takeException()) != null) {
            problems.add('${e.key}: ${'$ex'.split('\n').first}');
          }
        }
        expect(problems, isEmpty, reason: problems.join('\n'));
        await disposeApp(t, db);
      });
    });
  }

  testWidgets('system scale above 200% is capped; fixed choice wins', (t) async {
    t.platformDispatcher.textScaleFactorTestValue = 3.0;
    addTearDown(t.platformDispatcher.clearTextScaleFactorTestValue);
    final db = await pumpApp(t, size: const Size(412, 915));
    final ctx = t.element(find.byType(Navigator).first);
    expect(MediaQuery.textScalerOf(ctx).scale(10), 20);
    await disposeApp(t, db);
    final db2 = await pumpApp(
      t,
      size: const Size(412, 915),
      settings: const AppSettings(textScale: 1.3),
    );
    expect(
      MediaQuery.textScalerOf(t.element(find.byType(Navigator).first)).scale(10),
      closeTo(13, 0.01),
    );
    await disposeApp(t, db2);
  });
}
