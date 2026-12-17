import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:sls_app/app/app_settings.dart';
import 'package:sls_app/data/repositories/audit_repository.dart';
import 'package:sls_app/data/repositories/design_repository.dart';
import 'package:sls_app/designsystem/label_preview.dart';
import 'package:sls_layout/sls_layout.dart';

import '../widgets/harness.dart';

const en = AppSettings(locale: Locale('en'));

void main() {
  testWidgets('hero shows the last design on the paper roll', (t) async {
    final db = await pumpApp(t, settings: en);
    expect(find.text('What are we printing today?'), findsOneWidget);
    await t.runAsync(
      () => DesignRepository(
        db,
        AuditRepository(db),
      ).create(TemplateCatalog.byId('price_40x30')!.instantiate(id: 'h1', name: 'Milk')),
    );
    await settle(t);
    final roll = t.widget<PaperRollPreview>(find.byType(PaperRollPreview));
    expect(roll.document?.id, 'h1');
    await disposeApp(t, db);
  });

  testWidgets('search filters templates and says when nothing matches', (t) async {
    final db = await pumpApp(t, settings: en);
    expect(find.byKey(const Key('qa-new')), findsOneWidget, reason: 'bento visible');
    await t.enterText(find.byKey(const Key('home-search')), 'shipping');
    await settle(t);
    expect(find.byKey(const Key('qa-new')), findsNothing, reason: 'bento hides while searching');
    expect(find.byKey(const ValueKey('tpl-shipping_100x150')), findsOneWidget);
    expect(find.byKey(const ValueKey('tpl-price_40x30')), findsNothing);
    await t.enterText(find.byKey(const Key('home-search')), 'zzzz');
    await settle(t);
    expect(find.text('No matching templates'), findsOneWidget);
    await disposeApp(t, db);
  });

  testWidgets('create button opens the four ways to start; assistant opens', (t) async {
    final db = await pumpApp(t, size: const Size(412, 915), settings: en);
    await t.tap(find.byKey(const Key('create-fab')));
    await settle(t);
    for (final k in ['blank', 'template', 'assistant', 'data']) {
      expect(find.byKey(Key('create-$k')), findsOneWidget);
    }
    await t.tap(find.byKey(const Key('create-assistant')));
    await settle(t);
    expect(find.byKey(const Key('assistant-input')), findsOneWidget);
    await disposeApp(t, db);
  });

  testWidgets('bento tiles route to templates and data; printer tile to add printer', (t) async {
    final db = await pumpApp(t, settings: en);
    await scrollHomeTo(t, find.byKey(const Key('qa-template')));
    await t.tap(find.byKey(const Key('qa-template')));
    await settle(t);
    expect(find.byKey(const ValueKey('cat-shipping')), findsOneWidget);
    await t.tap(find.text('Home').first);
    await settle(t);
    await scrollHomeTo(t, find.byKey(const Key('qa-import')));
    await t.tap(find.byKey(const Key('qa-import')));
    await settle(t);
    expect(find.byKey(const Key('data-paste')), findsOneWidget);
    await t.tap(find.text('Home').first);
    await settle(t);
    await scrollHomeTo(t, find.byKey(const Key('qa-printers')));
    await t.tap(find.byKey(const Key('qa-printers')));
    await settle(t);
    expect(find.byKey(const Key('save-printer')), findsOneWidget);
    await disposeApp(t, db);
  });

  testWidgets('dark theme and phone bar: no rail, settings in the header', (t) async {
    final db = await pumpApp(
      t,
      size: const Size(412, 915),
      settings: const AppSettings(locale: Locale('en'), themeMode: ThemeMode.dark),
    );
    expect(Theme.of(t.element(find.byKey(const Key('home-search')))).brightness, Brightness.dark);
    expect(find.byType(NavigationRail), findsNothing);
    await t.tap(find.byKey(const Key('home-settings')));
    await settle(t);
    expect(find.text('Appearance'), findsOneWidget);
    await disposeApp(t, db);
  });
}
