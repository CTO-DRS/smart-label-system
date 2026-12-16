import 'dart:ui' as ui;

import 'package:flutter/gestures.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:sls_app/app/app_settings.dart';
import 'package:sls_app/data/db/database.dart';
import 'package:sls_app/data/repositories/audit_repository.dart';
import 'package:sls_app/data/repositories/design_repository.dart';
import 'package:sls_app/features/editor/domain/interaction.dart';
import 'package:sls_app/features/editor/presentation/image_insert.dart';
import 'package:sls_app/shared/files/file_access.dart';
import 'package:sls_core/sls_core.dart';

import '../helpers.dart';
import '../widgets/harness.dart';
import 'fakes.dart';

ElementCommon c(String id, int x, int y, int w, int h, {int z = 0, double rot = 0}) =>
    ElementCommon(
      id: id,
      zIndex: z,
      frame: Frame(x: x, y: y, width: w, height: h, rotation: rot),
    );

LabelDocument sample() => LabelDocument(
  id: 'p4',
  name: 'P4',
  canvas: const LabelCanvas(width: 5000, height: 2500),
  elements: [
    TextElement(c('t', 500, 300, 2000, 600, z: 0), text: 'Tea', maxLines: 1),
    RectElement(c('r', 3200, 300, 1000, 800, z: 1)),
    RectElement(c('r2', 3200, 1500, 1000, 600, z: 2)),
  ],
);

Future<AppDatabase> open(WidgetTester t, {FakeFileAccess? fake}) async {
  final db = memoryDb();
  await t.runAsync(() => DesignRepository(db, AuditRepository(db)).create(sample()));
  await pumpApp(
    t,
    db: db,
    settings: const AppSettings(locale: Locale('en')),
    overrides: [if (fake != null) fileAccessProvider.overrideWithValue(fake)],
  );
  await scrollHomeTo(t, find.byKey(const ValueKey('design-p4')));
  await t.tap(find.byKey(const ValueKey('design-p4')));
  await settle(t);
  return db;
}

Future<LabelDocument> stored(WidgetTester t, AppDatabase db) async =>
    (await t.runAsync(() => DesignRepository(db, AuditRepository(db)).load('p4')))!;

/// Screen point of a document point on the canvas (fit view, centred).
Offset docToScreen(WidgetTester t, double x, double y) {
  final box = t.getRect(find.byKey(const Key('label-canvas')));
  final s = ((box.width - 64) / 5000).clamp(0.0, (box.height - 64) / 2500);
  final ox = box.left + (box.width - 5000 * s) / 2, oy = box.top + (box.height - 2500 * s) / 2;
  return Offset(ox + x * s, oy + y * s);
}

void main() {
  test('elementsInRect: any overlap, either drag direction, hidden skipped, rotation aware', () {
    final doc = sample().copyWith(
      elements: [
        ...sample().elements,
        RectElement(c('hidden', 0, 0, 100, 100).copyWith(visible: false)),
        RectElement(c('rot', 4000, 2000, 900, 100, rot: 90)),
      ],
    );
    expect(elementsInRect(doc, 3000, 0, 4300, 1000), {'r'});
    expect(elementsInRect(doc, 4300, 2200, 3000, 0), {'r', 'r2'});
    expect(elementsInRect(doc, 0, 0, 50, 50), isEmpty);
    // Rotated 90°: the 900×100 bar spans y 1650..2450 around its centre.
    expect(elementsInRect(doc, 4400, 1600, 4500, 1700), {'rot'});
  });

  testWidgets('mouse drag on empty canvas draws a marquee and selects what it touches', (t) async {
    final db = await open(t);
    final g = await t.startGesture(docToScreen(t, 3000, 100), kind: PointerDeviceKind.mouse);
    await g.moveTo(docToScreen(t, 4400, 1200));
    await t.pump();
    await g.moveTo(docToScreen(t, 4500, 2400));
    await t.pump();
    expect(find.byKey(const Key('marquee')), findsOneWidget);
    await g.up();
    await settle(t);
    expect(find.byKey(const Key('marquee')), findsNothing);
    expect(find.byTooltip('Distribute horizontally'), findsNothing, reason: 'only 2 selected');
    expect(find.byTooltip('Group'), findsOneWidget, reason: 'two elements selected');
    await disposeApp(t, db);
  });

  testWidgets('double tap a text to edit it in place; Enter commits, undo restores', (t) async {
    final db = await open(t);
    final p = docToScreen(t, 1500, 600);
    await t.tapAt(p);
    await t.pump(const Duration(milliseconds: 60));
    await t.tapAt(p);
    await settle(t);
    expect(find.byKey(const Key('inline-text-editor')), findsOneWidget);
    await t.enterText(find.byKey(const Key('inline-text-editor')), 'شاي أخضر');
    await t.testTextInput.receiveAction(TextInputAction.done);
    await settle(t);
    expect(find.byKey(const Key('inline-text-editor')), findsNothing);
    await waitAutosave(t);
    expect(((await stored(t, db)).elementById('t')! as TextElement).text, 'شاي أخضر');
    await t.tap(find.byKey(const Key('undo')));
    await waitAutosave(t);
    expect(((await stored(t, db)).elementById('t')! as TextElement).text, 'Tea');
    await disposeApp(t, db);
  });

  testWidgets('Enter on a selected text and the toolbar button open the editor; Esc cancels', (
    t,
  ) async {
    final db = await open(t);
    await t.tapAt(docToScreen(t, 1500, 600));
    await settle(t);
    await t.tap(find.byKey(const Key('edit-text-inline')));
    await settle(t);
    expect(find.byKey(const Key('inline-text-editor')), findsOneWidget);
    await t.sendKeyEvent(LogicalKeyboardKey.escape);
    await settle(t);
    expect(find.byKey(const Key('inline-text-editor')), findsNothing);
    await t.tapAt(docToScreen(t, 1500, 600));
    await settle(t);
    await t.sendKeyEvent(LogicalKeyboardKey.enter);
    await settle(t);
    expect(find.byKey(const Key('inline-text-editor')), findsOneWidget);
    await t.sendKeyEvent(LogicalKeyboardKey.backspace);
    await settle(t);
    expect(find.byKey(const ValueKey('layer-t')), findsOneWidget, reason: 'typing never deletes');
    await disposeApp(t, db);
  });

  testWidgets('dragging a layer handle changes the stacking order', (t) async {
    final db = await open(t);
    // Top-most first: r2, r, t. The handle is wired to the list; drop the
    // text (index 2) at the top (index 0) as a drag would.
    expect(find.byKey(const ValueKey('drag-handle-t')), findsOneWidget);
    t.widget<ReorderableListView>(find.byType(ReorderableListView)).onReorderItem!(2, 0);
    await settle(t);
    await waitAutosave(t);
    final order = (await stored(t, db)).paintOrder.map((e) => e.id).toList();
    expect(order.last, 't');
    await disposeApp(t, db);
  });

  testWidgets('insert image: pick PNG → dithered preview → image element', (t) async {
    final png = await t.runAsync(() async {
      final rec = ui.PictureRecorder();
      final canvas = Canvas(rec);
      canvas.drawRect(const Rect.fromLTWH(0, 0, 80, 40), Paint()..color = Colors.white);
      canvas.drawCircle(const Offset(40, 20), 15, Paint()..color = Colors.grey);
      final img = await rec.endRecording().toImage(80, 40);
      return (await img.toByteData(format: ui.ImageByteFormat.png))!.buffer.asUint8List();
    });
    final bmp = await t.runAsync(() => ditherPreview(png!, 40, 20));
    expect((bmp!.width, bmp.height), (40, 20));
    final fake = FakeFileAccess()..toOpen = PickedFile('logo.png', png!);
    final db = await open(t, fake: fake);
    await t.tap(find.byKey(const Key('add-image')));
    await settle(t);
    expect(fake.opened.single, ['png', 'jpg', 'jpeg']);
    expect(find.byKey(const Key('image-insert-dialog')), findsOneWidget);
    await t.tap(find.byKey(const Key('image-insert-confirm')));
    await settle(t);
    await waitAutosave(t);
    final img = (await stored(t, db)).elements.whereType<ImageElement>().single;
    expect(img.frame.width / img.frame.height, closeTo(2, 0.05));
    expect(img.assetId, sha256Hex(png));
    await disposeApp(t, db);
  });

  testWidgets('a non-image file is refused with a message', (t) async {
    final fake = FakeFileAccess()..toOpen = PickedFile('x.png', Uint8List.fromList([1, 2, 3]));
    final db = await open(t, fake: fake);
    await t.tap(find.byKey(const Key('add-image')));
    await settle(t);
    expect(find.text('Unsupported file: choose a PNG or JPG image'), findsOneWidget);
    expect(find.byKey(const Key('image-insert-dialog')), findsNothing);
    await disposeApp(t, db);
  });
}
