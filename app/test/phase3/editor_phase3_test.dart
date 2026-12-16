import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:sls_app/app/app_settings.dart';
import 'package:sls_app/data/db/database.dart';
import 'package:sls_app/data/repositories/audit_repository.dart';
import 'package:sls_app/data/repositories/design_repository.dart';
import 'package:sls_app/features/editor/application/replace_document.dart';
import 'package:sls_app/features/editor/presentation/canvas/mm_rulers.dart';
import 'package:sls_app/features/editor/presentation/panels/binding_editor.dart';
import 'package:sls_core/sls_core.dart';
import 'package:sls_layout/sls_layout.dart';

import '../widgets/harness.dart';

ElementCommon c(String id, int x, int y, int w, int h, {DataBinding? b}) => ElementCommon(
  id: id,
  frame: Frame(x: x, y: y, width: w, height: h),
  binding: b,
);

Future<AppDatabase> openDesign(WidgetTester t, LabelDocument doc) async {
  final db = await pumpApp(
    t,
    size: const Size(1400, 3200),
    settings: const AppSettings(locale: Locale('en')),
  );
  await t.runAsync(() => DesignRepository(db, AuditRepository(db)).create(doc));
  await settle(t);
  await scrollHomeTo(t, find.byKey(ValueKey('design-${doc.id}')));
  await t.tap(find.byKey(ValueKey('design-${doc.id}')));
  await settle(t);
  return db;
}

Future<LabelDocument?> stored(WidgetTester t, AppDatabase db, String id) =>
    t.runAsync(() => DesignRepository(db, AuditRepository(db)).load(id)).then((d) => d);

void main() {
  testWidgets('review panel lists a cut-off element and fixes it in one undoable step', (t) async {
    final doc = LabelDocument(
      id: 'r1',
      name: 'Review me',
      canvas: const LabelCanvas(width: 5000, height: 2500),
      elements: [RectElement(c('r', 4500, 2000, 1000, 1000), cornerRadius: 0)],
    );
    final db = await openDesign(t, doc);
    await t.tap(find.byKey(const Key('review')));
    await settle(t);
    expect(find.byKey(const Key('review-panel')), findsOneWidget);
    expect(find.textContaining('outside the label'), findsOneWidget);
    await t.tap(find.byKey(const Key('fix-element.outside-r')));
    await settle(t);
    expect(find.textContaining('outside the label'), findsNothing);
    await waitAutosave(t);
    final f = (await stored(t, db, 'r1'))!.elementById('r')!.frame;
    expect(f.right <= 5000 && f.bottom <= 2500, isTrue, reason: 'fitted into the label');
    await t.tap(find.byKey(const Key('undo')));
    await settle(t);
    expect(find.textContaining('outside the label'), findsOneWidget);
    await disposeApp(t, db);
  });

  testWidgets('binding editor: field chip, format preset and live sample', (t) async {
    final doc = LabelDocument(
      id: 'b1',
      name: 'Bind me',
      canvas: const LabelCanvas(width: 5000, height: 2500),
      elements: [TextElement(c('t', 200, 200, 4000, 800), text: 'Price')],
    );
    final db = await openDesign(t, doc);
    // Tap the title, not the trailing visibility/lock buttons.
    await t.tapAt(t.getTopLeft(find.byKey(const ValueKey('layer-t'))) + const Offset(70, 24));
    await settle(t);
    final editor = find.byKey(const Key('binding-editor'));
    expect(editor, findsOneWidget);
    await t.tap(find.byKey(const Key('field-price')));
    await settle(t);
    await t.tap(find.byKey(const Key('preset-currency:SAR:2:ar')));
    await settle(t);
    expect(find.text('12.50 ر.س'), findsOneWidget, reason: 'live sample');
    await waitAutosave(t);
    final e = (await stored(t, db, 'b1'))!.elementById('t')!;
    expect(e.binding?.field, 'price');
    expect(e.binding?.format, 'currency:SAR:2:ar');
    await disposeApp(t, db);
  });

  testWidgets('rulers and floating palette toggles', (t) async {
    final doc = LabelDocument(
      id: 'p1',
      name: 'Palette',
      canvas: const LabelCanvas(width: 5000, height: 2500),
    );
    final db = await openDesign(t, doc);
    expect(find.byKey(const Key('tool-palette')), findsOneWidget);
    expect(find.byKey(const Key('mm-rulers')), findsOneWidget);
    await t.tap(find.byKey(const Key('tool-rulers')));
    await settle(t);
    expect(find.byKey(const Key('mm-rulers')), findsNothing);
    await t.tap(find.byKey(const Key('add-qr')));
    await settle(t);
    await waitAutosave(t);
    expect((await stored(t, db, 'p1'))!.elements.single, isA<QrElement>());
    await disposeApp(t, db);
  });

  test('ruler steps keep major ticks ≥ 48 px apart', () {
    for (final px in [0.5, 1.0, 3.0, 8.0, 20.0, 60.0]) {
      final (major, minor) = rulerSteps(px);
      expect(major * px, greaterThanOrEqualTo(48));
      expect(major % minor, 0);
    }
  });

  test('BindingEditor.sample merges one element with a sample record', () {
    final d = LabelDocument(
      id: 'x',
      name: 'x',
      canvas: const LabelCanvas(width: 5000, height: 2500),
      elements: [
        TextElement(
          c(
            't',
            0,
            0,
            3000,
            500,
            b: const DataBinding(field: r'$seq', format: 'pad:6|prefix:SN'),
          ),
          text: '',
        ),
      ],
    );
    expect(BindingEditor.sample(d, d.elements.single), 'SN000001');
  });

  test('ReplaceDocument keeps the design id and prunes the selection', () {
    final a = LabelDocument(
      id: 'keep',
      name: 'a',
      canvas: const LabelCanvas(width: 5000, height: 2500),
      elements: [RectElement(c('r', 0, 0, 100, 100), cornerRadius: 0)],
    );
    final s = EditorState(document: a, selection: {'r'});
    final next = ReplaceDocument(a.copyWith(id: 'other', elements: const [])).apply(s);
    expect(next.document.id, 'keep');
    expect(next.selection, isEmpty);
  });
}
