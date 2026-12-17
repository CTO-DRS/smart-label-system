import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:sls_app/data/db/database.dart';
import 'package:sls_app/features/printing/presentation/print_page.dart';
import 'package:sls_core/sls_core.dart';

import '../widgets/harness.dart';
import 'scan_test.dart' show openProductEditor;
import 'v040_utils.dart';

Future<Frame> frameOf(WidgetTester t, AppDatabase db, String id) async {
  await waitAutosave(t);
  return (await loadDoc(t, db))!.elements.firstWhere((e) => e.id == id).frame;
}

Future<void> selectName(WidgetTester t) async {
  await t.tap(find.byKey(const ValueKey('layer-name')));
  await settle(t);
}

void main() {
  testWidgets('Ctrl+N on Home opens «ملصق جديد» and creates a blank label', (t) async {
    final db = await pumpApp(t);
    await ctrl(t, LogicalKeyboardKey.keyN);
    expect(find.byKey(const Key('new-create')), findsOneWidget);
    await t.tap(find.byKey(const Key('new-create')));
    await settle(t);
    expect(find.byKey(const Key('label-canvas')), findsOneWidget);
    await disposeApp(t, db);
  });

  testWidgets('arrows nudge 1 mm, Shift+arrow 10 mm, Alt+arrow 0.1 mm', (t) async {
    final db = await openProductEditor(t, FakeScanner(null));
    await selectName(t);
    final x0 = (await frameOf(t, db, 'name')).x;
    await t.sendKeyEvent(LogicalKeyboardKey.arrowRight);
    await settle(t);
    final x1 = (await frameOf(t, db, 'name')).x;
    expect(x1 - x0, 100);
    await withKey(t, LogicalKeyboardKey.shiftLeft, LogicalKeyboardKey.arrowRight);
    final x2 = (await frameOf(t, db, 'name')).x;
    expect(x2 - x1, 1000, reason: 'Shift is the big step since v0.4.0');
    await withKey(t, LogicalKeyboardKey.altLeft, LogicalKeyboardKey.arrowLeft);
    final x3 = (await frameOf(t, db, 'name')).x;
    expect(x2 - x3, 10, reason: 'Alt is the fine step');
    await disposeApp(t, db);
  });

  testWidgets('Ctrl+S saves now; Ctrl+P in the editor prints the open design', (t) async {
    final db = await openProductEditor(t, FakeScanner(null), doc: productDoc(price: '5 SAR'));
    await selectName(t);
    await ctrl(t, LogicalKeyboardKey.keyS);
    expect(find.text('حُفظ'), findsOneWidget);
    await ctrl(t, LogicalKeyboardKey.keyP);
    expect(find.byType(PrintPage), findsOneWidget);
    await disposeApp(t, db);
  });

  testWidgets('Delete shows «حُذف العنصر» with «تراجع» that brings it back', (t) async {
    final db = await openProductEditor(t, FakeScanner(null));
    await selectName(t);
    await t.sendKeyEvent(LogicalKeyboardKey.delete);
    await settle(t);
    expect(find.text('حُذف العنصر'), findsOneWidget);
    await waitAutosave(t);
    expect((await loadDoc(t, db))!.elements.map((e) => e.id), isNot(contains('name')));
    await t.tap(find.text('تراجع'));
    await settle(t);
    await waitAutosave(t);
    expect((await loadDoc(t, db))!.elements.map((e) => e.id), contains('name'));
    await disposeApp(t, db);
  });

  testWidgets('shortcuts do not fire while typing in a text field', (t) async {
    final db = await openProductEditor(t, FakeScanner(null));
    await selectName(t);
    final field = find.byType(TextField).first;
    await t.tap(field);
    await settle(t, 4);
    final before = await frameOf(t, db, 'name');
    await t.sendKeyEvent(LogicalKeyboardKey.arrowRight);
    await settle(t);
    expect((await frameOf(t, db, 'name')).x, before.x);
    expect((await loadDoc(t, db))!.elements, hasLength(3));
    await disposeApp(t, db);
  });
}
