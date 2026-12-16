import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:sls_app/app/app.dart';
import 'package:sls_app/app/app_settings.dart';
import 'package:sls_app/app/router.dart';
import 'package:sls_app/data/repositories/audit_repository.dart';
import 'package:sls_app/data/repositories/design_repository.dart';
import 'package:sls_core/sls_core.dart';

import '../widgets/harness.dart';

Future<void> go(WidgetTester t, String path) async {
  ProviderScope.containerOf(t.element(find.byType(SlsApp))).read(routerProvider).go(path);
  for (var i = 0; i < 3; i++) {
    await settle(t);
  }
}

void main() {
  testWidgets('Arabic request → plan + preview → design created → editor with review', (t) async {
    final db = await pumpApp(t);
    await t.tap(find.byKey(const Key('hero-assistant')));
    await settle(t);
    expect(find.text('يعمل دون إنترنت — لا يغادر طلبك جهازك'), findsOneWidget);
    await t.enterText(
      find.byKey(const Key('assistant-input')),
      'صمم ملصق 40 في 30 مم فيه الاسم والسعر وباركود',
    );
    await t.tap(find.byKey(const Key('assistant-send')));
    await settle(t);
    expect(find.byKey(const Key('assistant-plan')), findsOneWidget);
    expect(find.text('40×30 مم'), findsOneWidget);
    expect(find.textContaining('إنشاء ملصق 40×30 مم'), findsOneWidget);
    expect(find.byKey(const Key('assistant-preview')), findsOneWidget);
    await scrollHomeTo(t, find.byKey(const Key('assistant-run')));
    await t.tap(find.byKey(const Key('assistant-run')));
    for (var i = 0; i < 4; i++) {
      await settle(t);
    }
    expect(find.byKey(const Key('label-canvas')), findsOneWidget);
    expect(find.byKey(const Key('review-panel')), findsOneWidget, reason: 'opens on review');
    final designs = await t.runAsync(
      () => DesignRepository(db, AuditRepository(db)).watchRecent().first,
    );
    final doc = designs!.single.document!;
    expect((doc.canvas.width, doc.canvas.height), (4000, 3000));
    expect(doc.meta['generatedBy'], 'assistant');
    expect(doc.elements.whereType<BarcodeElement>(), hasLength(1));
    await disposeApp(t, db);
  });

  testWidgets('example chip runs at once; gibberish is reported as not understood', (t) async {
    final db = await pumpApp(t, settings: const AppSettings(locale: Locale('en')));
    await go(t, Routes.assistant);
    await t.tap(find.byKey(const Key('example-1')));
    await settle(t);
    expect(find.byKey(const Key('assistant-plan')), findsOneWidget);
    expect(find.text('QR'), findsOneWidget);
    await t.enterText(find.byKey(const Key('assistant-input')), 'zzz qqq www');
    await t.tap(find.byKey(const Key('assistant-send')));
    await settle(t);
    expect(find.byKey(const Key('assistant-not-understood')), findsOneWidget);
    expect(find.byKey(const Key('assistant-run')), findsNothing);
    await disposeApp(t, db);
  });

  testWidgets('deep link ?q= interprets the request on open', (t) async {
    final db = await pumpApp(t, settings: const AppSettings(locale: Locale('en')));
    await go(t, '${Routes.assistant}?q=print 20 labels 58x40 with name and price');
    expect(find.byKey(const Key('assistant-plan')), findsOneWidget);
    expect(find.text('58×40 mm'), findsOneWidget);
    await disposeApp(t, db);
  });
}
