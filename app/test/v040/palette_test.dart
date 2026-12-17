import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:sls_app/app/app_settings.dart';
import 'package:sls_app/data/db/database.dart';

import '../helpers.dart';
import '../widgets/harness.dart';
import 'v040_utils.dart';

/// Home with one design (d1) and one product seeded; returns the product id.
Future<(AppDatabase, String)> openHome(WidgetTester t, {Locale locale = const Locale('ar')}) async {
  final db = memoryDb();
  await seedDesign(t, db, productDoc());
  final id = await seedProduct(t, db);
  await pumpApp(t, db: db, settings: AppSettings(locale: locale));
  return (db, id);
}

Future<void> openPalette(WidgetTester t) async {
  await ctrl(t, LogicalKeyboardKey.keyK);
  expect(find.byKey(const Key('palette')), findsOneWidget);
}

Future<void> type(WidgetTester t, String q) async {
  await t.enterText(find.byKey(const Key('palette-input')), q);
  await settle(t, 4);
}

void main() {
  testWidgets('Ctrl+K opens the palette; an Arabic query + Enter opens the page', (t) async {
    final (db, _) = await openHome(t);
    await openPalette(t);
    expect(find.text('ملصق جديد'), findsOneWidget, reason: 'commands show before typing');
    expect(find.text('حليب طازج'), findsNothing, reason: 'products only show when searching');
    await type(t, 'مكتبه'); // without the ta marbuta: normalized match
    expect(find.byKey(const Key('palette-item-go:/library')), findsOneWidget);
    await t.testTextInput.receiveAction(TextInputAction.done);
    await settle(t);
    expect(find.byKey(const Key('palette')), findsNothing);
    expect(find.byKey(const Key('library-search')), findsOneWidget);
    await disposeApp(t, db);
  });

  testWidgets('palette finds a product by bar code and opens it for editing', (t) async {
    final (db, id) = await openHome(t);
    await openPalette(t);
    await type(t, '6281007');
    await t.tap(find.byKey(Key('palette-item-product:$id')));
    await settle(t);
    expect(find.text('عدّل المنتج'), findsOneWidget);
    final name = t.widget<TextFormField>(find.byKey(const Key('product-name')));
    expect(name.controller!.text, 'حليب طازج');
    await disposeApp(t, db);
  });

  testWidgets('palette opens a design by name (English UI)', (t) async {
    final (db, _) = await openHome(t, locale: const Locale('en'));
    await openPalette(t);
    await type(t, 'ملصق رف');
    await t.tap(find.byKey(const Key('palette-item-design:d1')));
    await settle(t);
    expect(find.byKey(const Key('label-canvas')), findsOneWidget);
    await disposeApp(t, db);
  });

  testWidgets('arrow keys move the selection; no match shows a hint; Esc closes', (t) async {
    final (db, _) = await openHome(t, locale: const Locale('en'));
    await openPalette(t);
    await type(t, 'print');
    final tiles = find.byWidgetPredicate(
      (w) => w is ListTile && (w.key as ValueKey<String>?)?.value.startsWith('palette-item-') == true,
    );
    expect(tiles, findsAtLeastNWidgets(2));
    expect(t.widget<ListTile>(tiles.at(0)).selected, isTrue);
    await t.sendKeyEvent(LogicalKeyboardKey.arrowDown);
    await settle(t, 2);
    expect(t.widget<ListTile>(tiles.at(0)).selected, isFalse);
    expect(t.widget<ListTile>(tiles.at(1)).selected, isTrue);
    await type(t, 'zzzzqqq');
    expect(find.textContaining('No results'), findsOneWidget);
    await t.sendKeyEvent(LogicalKeyboardKey.escape);
    await settle(t);
    expect(find.byKey(const Key('palette')), findsNothing);
    await disposeApp(t, db);
  });
}
