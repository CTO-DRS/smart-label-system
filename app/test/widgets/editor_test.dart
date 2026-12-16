import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:sls_app/app/app_settings.dart';
import 'package:sls_app/data/db/database.dart';
import 'package:sls_app/data/repositories/audit_repository.dart';
import 'package:sls_app/data/repositories/design_repository.dart';
import 'package:sls_core/sls_core.dart';

import 'harness.dart';

Future<AppDatabase> openEditor(WidgetTester tester) async {
  final db = await pumpApp(tester, settings: const AppSettings(locale: Locale('en')));
  await tester.runAsync(
    () => DesignRepository(db, AuditRepository(db)).create(
      LabelDocument(id: 'd1', name: 'Blank', canvas: const LabelCanvas(width: 5000, height: 2500)),
    ),
  );
  await settle(tester);
  await scrollHomeTo(tester, find.byKey(const ValueKey('design-d1')));
  await tester.tap(find.byKey(const ValueKey('design-d1')));
  await settle(tester);
  expect(find.byKey(const Key('label-canvas')), findsOneWidget);
  return db;
}

Finder layerTiles() => find.byWidgetPredicate(
  (w) => w.key is ValueKey<String> && (w.key! as ValueKey<String>).value.startsWith('layer-'),
);

Future<LabelDocument?> stored(WidgetTester tester, AppDatabase db) =>
    tester.runAsync(() => DesignRepository(db, AuditRepository(db)).load('d1')).then((d) => d);

void main() {
  testWidgets('add element, undo/redo, autosave persists', (tester) async {
    final db = await openEditor(tester);
    expect(layerTiles(), findsNothing);
    expect(find.text('Label settings'), findsOneWidget, reason: 'inspector shows label settings');
    await tester.tap(find.byKey(const Key('add-text')));
    await settle(tester);
    expect(layerTiles(), findsOneWidget);
    expect(find.text('Position & size (mm)'), findsOneWidget, reason: 'new element is selected');
    await tester.tap(find.byKey(const Key('add-barcode')));
    await settle(tester);
    expect(layerTiles(), findsNWidgets(2));
    await tester.tap(find.byKey(const Key('undo')));
    await settle(tester);
    expect(layerTiles(), findsOneWidget);
    await tester.tap(find.byKey(const Key('redo')));
    await settle(tester);
    expect(layerTiles(), findsNWidgets(2));
    await waitAutosave(tester);
    final doc = await stored(tester, db);
    expect(doc!.elements.map((e) => e.kind), [ElementKind.text, ElementKind.barcode]);
    await disposeApp(tester, db);
  });

  testWidgets('select via layers, delete with toolbar, restore with Ctrl+Z', (tester) async {
    final db = await openEditor(tester);
    await tester.tap(find.byKey(const Key('add-rect')));
    await settle(tester);
    await tester.tap(find.byKey(const Key('add-ellipse')));
    await settle(tester);
    await tester.tap(layerTiles().last); // rectangle (bottom of stack)
    await settle(tester);
    await tester.tap(find.byTooltip('Delete'));
    await settle(tester);
    expect(layerTiles(), findsOneWidget);
    await tester.sendKeyDownEvent(LogicalKeyboardKey.controlLeft);
    await tester.sendKeyEvent(LogicalKeyboardKey.keyZ);
    await tester.sendKeyUpEvent(LogicalKeyboardKey.controlLeft);
    await settle(tester);
    expect(layerTiles(), findsNWidgets(2));
    await waitAutosave(tester);
    await disposeApp(tester, db);
  });

  testWidgets('rename label from inspector updates title and DB', (tester) async {
    final db = await openEditor(tester);
    await tester.enterText(find.byKey(const Key('doc-name')), 'Renamed');
    await tester.testTextInput.receiveAction(TextInputAction.done);
    await settle(tester);
    expect(find.text('Renamed'), findsWidgets);
    await waitAutosave(tester);
    expect((await stored(tester, db))!.name, 'Renamed');
    await disposeApp(tester, db);
  });

  testWidgets('dragging an element on the canvas moves it', (tester) async {
    final db = await openEditor(tester);
    await tester.tap(find.byKey(const Key('add-rect')));
    await settle(tester);
    await waitAutosave(tester);
    final before = (await stored(tester, db))!.elements.single.frame;
    final canvas = find.byKey(const Key('label-canvas'));
    final center = tester.getCenter(canvas);
    await tester.dragFrom(center, const Offset(60, 0));
    await settle(tester);
    await waitAutosave(tester);
    final after = (await stored(tester, db))!.elements.single.frame;
    expect(after.x, greaterThan(before.x));
    expect(after.y, before.y);
    await disposeApp(tester, db);
  });

  testWidgets('arrow keys nudge the selection by 1 mm', (tester) async {
    final db = await openEditor(tester);
    await tester.tap(find.byKey(const Key('add-ellipse')));
    await settle(tester);
    await tester.tap(find.byKey(const Key('label-canvas')), warnIfMissed: false);
    await settle(tester);
    await tester.tap(layerTiles().first);
    await settle(tester);
    await waitAutosave(tester);
    final before = (await stored(tester, db))!.elements.single.frame;
    await tester.sendKeyEvent(LogicalKeyboardKey.arrowRight);
    await settle(tester);
    await waitAutosave(tester);
    final after = (await stored(tester, db))!.elements.single.frame;
    expect(after.x - before.x, 100);
    await disposeApp(tester, db);
  });
}
