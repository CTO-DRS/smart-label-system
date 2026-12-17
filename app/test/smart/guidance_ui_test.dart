import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:sls_app/app/app_settings.dart';
import 'package:sls_core/sls_core.dart';
import 'package:sls_printing/sls_printing.dart';

import '../printing/fakes.dart';
import '../widgets/harness.dart';
import 'smart_test_utils.dart';

const phone = Size(412, 915);
const en = AppSettings(locale: Locale('en'));

Finder layers() => find.byWidgetPredicate(
  (w) => w.key is ValueKey<String> && (w.key! as ValueKey<String>).value.startsWith('layer-'),
);

void main() {
  testWidgets('home guide: tour, next step, checklist, dismiss, expert mode, reset', (t) async {
    final db = await pumpApp(t, size: phone);
    expect(find.byKey(const Key('tour-card')), findsOneWidget);
    expect(find.byKey(const Key('tip-no_printer')), findsOneWidget);
    expect(find.text('أول ملصق في 3 خطوات'), findsOneWidget);
    expect(find.text('0 من 3'), findsOneWidget);

    await tapKey(t, 'tour-next');
    expect(find.byKey(const Key('tour-page-1')), findsOneWidget);
    await tapKey(t, 'tour-close');
    expect(
      find.byKey(const Key('tour-card')),
      findsNothing,
      reason: 'never blocks; gone once seen',
    );

    await seedPrinter(t, db, tcpPrinter());
    await settle(t);
    expect(find.byKey(const Key('tip-printer_unverified')), findsOneWidget);
    expect(find.text('1 من 3'), findsOneWidget);

    await tapKey(t, 'tip-dismiss-printer_unverified');
    expect(find.byKey(const Key('tip-no_designs')), findsOneWidget);

    go(t, '/settings');
    await settle(t);
    await t.runAsync(
      () => Scrollable.ensureVisible(
        t.element(find.byKey(const Key('guidance-mode'))),
        alignment: 0.5,
      ),
    );
    await settle(t);
    await t.tap(find.text('خبير'));
    await settle(t);
    go(t, '/');
    await settle(t);
    expect(find.byKey(const Key('checklist')), findsNothing, reason: 'expert hides teaching');
    expect(find.byKey(const Key('tip-no_designs')), findsOneWidget, reason: 'next step stays');

    go(t, '/settings');
    await settle(t);
    await tapKey(t, 'reset-tips');
    await t.runAsync(
      () => Scrollable.ensureVisible(
        t.element(find.byKey(const Key('guidance-mode'))),
        alignment: 0.5,
      ),
    );
    await settle(t);
    await t.tap(find.text('مبتدئ'));
    await settle(t);
    go(t, '/');
    await settle(t);
    expect(find.byKey(const Key('tour-card')), findsOneWidget);
    expect(find.byKey(const Key('tip-printer_unverified')), findsOneWidget);
    await disposeApp(t, db);
  });

  testWidgets('coach marks on the editor: show me, do it for me, close', (t) async {
    final db = await pumpApp(t, settings: en);
    await seedDoc(
      t,
      db,
      LabelDocument(id: 'd1', name: 'Blank', canvas: const LabelCanvas(width: 5000, height: 2500)),
    );
    go(t, '/editor/d1');
    await settle(t);
    await settle(t);
    expect(find.byKey(const Key('coach-editor_add')), findsOneWidget);
    expect(find.text('1/3'), findsOneWidget);
    await t.tap(find.byKey(const Key('coach-show')));
    await settle(t, 4);
    expect(find.byKey(const Key('coach-highlight')), findsOneWidget);
    expect(layers(), findsNothing);
    await t.tap(find.byKey(const Key('coach-do')));
    await settle(t);
    expect(layers(), findsOneWidget, reason: '«do it for me» tapped add-text');
    expect(find.byKey(const Key('coach-editor_review')), findsOneWidget);
    await t.tap(find.byKey(const Key('coach-close')));
    await settle(t);
    expect(find.byKey(const Key('coach-editor_review')), findsNothing);
    go(t, '/');
    await settle(t);
    go(t, '/editor/d1');
    await settle(t);
    await settle(t);
    expect(find.byKey(const Key('coach-editor_add')), findsNothing, reason: 'dismissed for good');
    await disposeApp(t, db);
  });

  testWidgets('editor tips: label bigger than the roll shrinks in one tap; Arabic on ZPL', (
    t,
  ) async {
    final db = await pumpApp(t, settings: en);
    await seedPrinter(t, db, printerIn(PrinterLanguage.zpl)); // 50×25 roll
    await seedDoc(
      t,
      db,
      arabicDoc().copyWith(canvas: const LabelCanvas(width: 5800, height: 4000)),
    );
    go(t, '/editor/d1');
    await settle(t);
    expect(find.byKey(const Key('tip-label_oversize')), findsOneWidget);
    expect(find.textContaining('50×25'), findsOneWidget);
    await t.tap(find.byKey(const Key('tip-act-label_oversize')));
    await settle(t);
    expect(find.byKey(const Key('tip-label_oversize')), findsNothing);
    expect(find.byKey(const Key('tip-arabic_bitmap')), findsOneWidget);
    expect(find.textContaining('ZPL'), findsWidgets);
    await disposeApp(t, db);
  });

  testWidgets('no Arabic tip on a TSPL printer', (t) async {
    final db = await pumpApp(t, settings: en);
    await seedPrinter(t, db, printerIn(PrinterLanguage.tspl));
    await seedDoc(t, db, arabicDoc());
    go(t, '/editor/d1');
    await settle(t);
    expect(find.byKey(const Key('label-canvas')), findsOneWidget);
    expect(find.byKey(const Key('tip-arabic_bitmap')), findsNothing);
    await disposeApp(t, db);
  });

  testWidgets('help: «?» sheet, help center search, «قوالبي» list', (t) async {
    final db = await pumpApp(t, size: phone);
    await tapKey(t, 'help-home');
    expect(find.byKey(const Key('help-sheet')), findsOneWidget);
    expect(find.text('أول ملصق في 3 خطوات'), findsWidgets);
    await tapKey(t, 'open-help-center');
    await t.enterText(find.byKey(const Key('help-search')), 'طابعه');
    await settle(t, 4);
    expect(find.byKey(const Key('help-add_printer')), findsOneWidget);
    await t.enterText(find.byKey(const Key('help-search')), 'zzzz');
    await settle(t, 4);
    expect(find.byKey(const Key('help-empty')), findsOneWidget);

    await seedDoc(t, db, arabicDoc(id: 'tpl1'), kind: 'template');
    go(t, '/templates');
    await settle(t);
    await tapKey(t, 'cat-mine');
    expect(find.byKey(const Key('my-template-tpl1')), findsOneWidget);
    await tapKey(t, 'my-template-tpl1');
    expect(find.byKey(const Key('label-canvas')), findsOneWidget);
    await disposeApp(t, db);
  });
}
