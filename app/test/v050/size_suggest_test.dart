import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:sls_app/app/app.dart';
import 'package:sls_app/features/editor/application/editor_controller.dart';
import 'package:sls_core/sls_core.dart';

import '../printing/fakes.dart';
import '../smart/smart_test_utils.dart';
import '../widgets/harness.dart';

/// 100 × 50 mm with one 14 pt Arabic name: readable down to 50 %.
LabelDocument bigDoc() => LabelDocument(
  id: 'd1',
  name: 'كبير',
  canvas: const LabelCanvas(width: 10000, height: 5000),
  elements: const [
    TextElement(
      ElementCommon(
        id: 't1',
        name: 'الاسم',
        frame: Frame(x: 500, y: 500, width: 9000, height: 2000),
        style: ElementStyle(fontSizePt: 14),
      ),
      text: 'تمر سكري',
    ),
  ],
);

void main() {
  testWidgets('editor «مقاس أنسب» suggests 50 × 25 mm and scales the design', (t) async {
    final db = await pumpApp(t, size: const Size(412, 915));
    await seedPrinter(t, db, tcpPrinter());
    await seedDoc(t, db, bigDoc());
    go(t, '/editor/d1');
    for (var i = 0; i < 3; i++) {
      await settle(t);
    }
    // The first-run coach card is up; it must step aside for the sheet.
    expect(find.byKey(const Key('coach-close')), findsOneWidget);
    await t.tap(find.byKey(const Key('editor-menu')));
    await settle(t);
    await t.tap(find.byKey(const Key('menu-size')));
    await settle(t);
    expect(find.byKey(const Key('size-suggest')), findsOneWidget);
    expect(find.byKey(const Key('coach-close')), findsNothing);
    expect(find.text('\u206650 × 25\u2069 مم'), findsOneWidget);
    expect(find.textContaining('أصغر مقاس يتسع للتصميم مقروءًا'), findsOneWidget);
    expect(find.textContaining('«الاسم» يحتاج 7.0 نقطة طباعية'), findsOneWidget);
    await t.tap(find.byKey(const Key('size-apply')));
    await settle(t);
    expect(find.byKey(const Key('size-suggest')), findsNothing);
    expect(
      find.byKey(const Key('coach-close')),
      findsOneWidget,
      reason: 'back once the sheet closes',
    );
    final doc = ProviderScope.containerOf(
      t.element(find.byType(SlsApp)),
    ).read(editorControllerProvider('d1')).document!;
    expect((doc.canvas.width, doc.canvas.height), (5000, 2500));
    expect(doc.elements.single.style.fontSizePt, 7);
    await disposeApp(t, db);
  });

  testWidgets('wizard results show the suggestion and apply it to the picked layout', (t) async {
    final db = await pumpApp(t, size: const Size(412, 915));
    go(t, '/create');
    await settle(t);
    await tapKey(t, 'opt-purpose-shelf');
    await tapKey(t, 'opt-language-ar');
    await t.enterText(find.byType(TextField), 'أرز');
    await settle(t, 4);
    await tapKey(t, 'wizard-next');
    await tapKey(t, 'wizard-skip'); // price
    await tapKey(t, 'wizard-skip'); // barcode
    await tapKey(t, 'opt-size-58x40');
    await tapKey(t, 'wizard-next');
    final card = find.byKey(const Key('size-suggest'));
    await t.ensureVisible(card);
    expect(card, findsOneWidget);
    final apply = find.byKey(const Key('size-apply'));
    expect(apply, findsOneWidget, reason: 'a 58 × 40 shelf label with one name can be smaller');
    await tapKey(t, 'size-apply');
    await t.ensureVisible(card);
    expect(find.textContaining('المقاس الحالي'), findsOneWidget);
    expect(find.byKey(const Key('size-apply')), findsNothing);
    await tapKey(t, 'wizard-template');
    final saved = (await templates(t, db)).single;
    expect(saved.width * saved.height, lessThan(5800 * 4000));
    await disposeApp(t, db);
  });
}
