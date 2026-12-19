import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:sls_app/app/app.dart';
import 'package:sls_app/app/app_settings.dart';
import 'package:sls_app/app/router.dart';
import 'package:sls_app/core/theme/palette.dart';
import 'package:sls_app/data/repositories/settings_repository.dart';
import 'package:sls_app/features/queue/application/batch_queue_source.dart';
import 'package:sls_app/features/queue/application/queue_providers.dart';
import 'package:sls_printing/sls_printing.dart';

import '../screenshots/screenshots_test.dart' show seed;
import '../theme/contrast_test.dart' show contrast;
import '../widgets/harness.dart';

/// Accessibility (ADR 0019): Flutter's guideline matchers on the main
/// screens, Arabic screen-reader labels on the canvas and the print queue,
/// the high-contrast palettes (WCAG AAA) and the settings section.
void main() {
  const screens = {
    'home': '/',
    'library': '/library',
    'print': '/print/d1',
    'wizard': '/create',
    'settings': '/settings',
    'queue': '/printers/queue',
    'editor': '/editor/d1',
  };

  Future<GoRouterLike> open(WidgetTester t, {AppSettings settings = const AppSettings()}) async {
    final (db, _) = (await t.runAsync(seed))!;
    await pumpApp(
      t,
      db: db,
      size: const Size(412, 915),
      settings: settings,
      overrides: [queueStoreProvider.overrideWithValue(MemoryQueueStore())],
    );
    addTearDown(() => disposeApp(t, db));
    return GoRouterLike(t);
  }

  for (final hc in [false, true]) {
    screens.forEach((name, path) {
      testWidgets('$name meets tap-target, label and contrast guidelines${hc ? ' (HC)' : ''}', (
        t,
      ) async {
        final h = t.ensureSemantics();
        final r = await open(t, settings: AppSettings(highContrast: hc));
        await r.go(path);
        await expectLater(t, meetsGuideline(androidTapTargetGuideline));
        await expectLater(t, meetsGuideline(labeledTapTargetGuideline));
        await expectLater(t, meetsGuideline(textContrastGuideline));
        h.dispose();
      });
    });
  }

  testWidgets('canvas elements and queue jobs have Arabic screen-reader labels', (t) async {
    final h = t.ensureSemantics();
    final r = await open(t);
    await r.go('/editor/d1');
    expect(find.bySemanticsLabel(RegExp(r'^لوحة الملصق، \d+ عناصر$')), findsOneWidget);
    expect(find.bySemanticsLabel(RegExp(r'^(نص|باركود|رمز QR): ')), findsWidgets);
    final q = await t.runAsync(
      () => ProviderScope.containerOf(
        t.element(find.byType(SlsApp)),
      ).read(queueEngineProvider.future),
    );
    await t.runAsync(
      () => q!.enqueue(
        printerId: 'p1',
        title: 'ملصق منتج',
        totalUnits: 10,
        spec: const BatchQueueSpec(designId: 'd1').toJson(),
        needsApproval: true,
        requestedBy: 'ريم',
      ),
    );
    await r.go('/printers/queue');
    expect(
      find.bySemanticsLabel(RegExp(r'^مهمة طباعة .*ملصق منتج.*، .+، 0 من 10$')),
      findsOneWidget,
    );
    h.dispose();
  });

  test('high-contrast palettes reach WCAG AAA (7:1) for text', () {
    for (final c in [SlsPalette.highContrastLight, SlsPalette.highContrastDark]) {
      for (final (a, b) in [
        (c.onSurface, c.surface),
        (c.onSurfaceVariant, c.surface),
        (c.onSurface, c.surfaceContainerHigh),
        (c.onPrimary, c.primary),
        (c.onPrimaryContainer, c.primaryContainer),
        (c.primary, c.surface),
        (c.outline, c.surface),
      ]) {
        expect(contrast(a, b), greaterThanOrEqualTo(7), reason: '${c.brightness} $a/$b');
      }
    }
  });

  testWidgets('accessibility section switches high contrast and text size, and persists', (
    t,
  ) async {
    final (db, _) = (await t.runAsync(seed))!;
    await pumpApp(t, db: db, size: const Size(1280, 900));
    final r = GoRouterLike(t);
    await r.go('/settings');
    await t.tap(find.byKey(const Key('a11y-high-contrast')));
    await settle(t);
    expect(
      Theme.of(t.element(find.byKey(const Key('a11y-preview')))).colorScheme.surface,
      anyOf(Colors.white, Colors.black),
    );
    await t.tap(find.byKey(const Key('a11y-text-160')));
    await settle(t);
    expect(
      MediaQuery.textScalerOf(t.element(find.byKey(const Key('a11y-preview')))).scale(10),
      closeTo(16, 0.01),
    );
    final repo = SettingsRepository(db);
    expect(await t.runAsync(() => repo.readBool(SettingsRepository.highContrast)), isTrue);
    expect(await t.runAsync(() => repo.read(SettingsRepository.textScale)), 1.6);
    final back = (await t.runAsync(() => loadAppSettings(repo)))!;
    expect((back.highContrast, back.textScale), (true, 1.6));
    await disposeApp(t, db);
  });
}

class GoRouterLike {
  GoRouterLike(this.t);
  final WidgetTester t;
  Future<void> go(String path) async {
    ProviderScope.containerOf(t.element(find.byType(SlsApp))).read(routerProvider).go(path);
    for (var i = 0; i < 4; i++) {
      await settle(t);
    }
  }
}
