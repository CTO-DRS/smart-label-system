import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:sls_app/app/app_settings.dart';
import 'package:sls_app/data/repositories/audit_repository.dart';
import 'package:sls_app/data/repositories/design_repository.dart';
import 'package:sls_app/data/repositories/settings_repository.dart';
import 'package:sls_layout/sls_layout.dart';

import 'harness.dart';

void main() {
  testWidgets('home shows Arabic RTL dashboard with empty state', (tester) async {
    final db = await pumpApp(tester);
    expect(find.text('ماذا نطبع اليوم؟'), findsOneWidget);
    await scrollHomeTo(tester, find.text('لا توجد تصاميم بعد. ابدأ بملصق فارغ أو من قالب.'));
    expect(find.text('لا توجد تصاميم بعد. ابدأ بملصق فارغ أو من قالب.'), findsOneWidget);
    await tester.drag(find.byType(CustomScrollView), const Offset(0, 3000));
    await settle(tester, 4);
    final dir = Directionality.of(tester.element(find.byKey(const Key('qa-new'))));
    expect(dir, TextDirection.rtl);
    expect(find.byType(NavigationRail), findsOneWidget, reason: 'wide layout');
    await disposeApp(tester, db);
  });

  testWidgets('creating a blank label opens the editor and persists it', (tester) async {
    final db = await pumpApp(tester);
    await scrollHomeTo(tester, find.byKey(const Key('qa-new')));
    await tester.tap(find.byKey(const Key('qa-new')));
    await settle(tester);
    await tester.enterText(find.byKey(const Key('new-name')), 'ملصق اختبار');
    await tester.enterText(find.byKey(const Key('new-w')), '58');
    await tester.enterText(find.byKey(const Key('new-h')), '40');
    await tester.tap(find.byKey(const Key('new-create')));
    await settle(tester);
    expect(find.text('ملصق اختبار'), findsWidgets);
    expect(find.byKey(const Key('label-canvas')), findsOneWidget);
    final recent = await tester.runAsync(
      () => DesignRepository(db, AuditRepository(db)).watchRecent().first,
    );
    expect(recent!.single.width, 5800);
    await disposeApp(tester, db);
  });

  testWidgets('new label dialog rejects width over 104 mm', (tester) async {
    final db = await pumpApp(tester);
    await scrollHomeTo(tester, find.byKey(const Key('qa-new')));
    await tester.tap(find.byKey(const Key('qa-new')));
    await settle(tester);
    await tester.enterText(find.byKey(const Key('new-w')), '120');
    await tester.tap(find.byKey(const Key('new-create')));
    await settle(tester);
    expect(find.text('المقاس غير صالح (1–104 مم للعرض)'), findsOneWidget);
    await disposeApp(tester, db);
  });

  testWidgets('recent designs list shows stored designs; narrow layout uses bottom bar', (
    tester,
  ) async {
    final db = await pumpApp(
      tester,
      size: const Size(420, 860),
      settings: const AppSettings(locale: Locale('en')),
    );
    await tester.runAsync(
      () => DesignRepository(
        db,
        AuditRepository(db),
      ).create(TemplateCatalog.byId('price_40x30')!.instantiate(id: 'd1', name: 'Milk price')),
    );
    await settle(tester);
    expect(find.byType(NavigationRail), findsNothing);
    expect(find.byKey(const Key('create-fab')), findsOneWidget, reason: 'floating bar + create');
    await scrollHomeTo(tester, find.text('Milk price'));
    expect(find.text('Milk price'), findsOneWidget);
    await disposeApp(tester, db);
  });

  testWidgets('templates page creates a design from a template', (tester) async {
    final db = await pumpApp(tester, settings: const AppSettings(locale: Locale('en')));
    await tester.tap(find.text('Templates').first);
    await settle(tester);
    await tester.tap(find.byKey(const ValueKey('cat-shipping')));
    await settle(tester);
    await tester.tap(find.byKey(const ValueKey('tpl-shipping_100x150')));
    await settle(tester);
    expect(find.byKey(const Key('label-canvas')), findsOneWidget);
    expect(find.textContaining('Shipping label'), findsWidgets);
    await disposeApp(tester, db);
  });

  testWidgets('settings switch language to English and persist', (tester) async {
    final db = await pumpApp(tester);
    await tester.tap(find.text('الإعدادات').first);
    await settle(tester);
    await tester.tap(find.text('English'));
    await settle(tester);
    expect(find.text('Settings'), findsWidgets);
    expect(Directionality.of(tester.element(find.text('Appearance'))), TextDirection.ltr);
    final stored = await tester.runAsync(
      () => SettingsRepository(db).readString(SettingsRepository.locale),
    );
    expect(stored, 'en');
    await disposeApp(tester, db);
  });
}
