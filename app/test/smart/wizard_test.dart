import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:sls_app/app/app_settings.dart';

import '../widgets/harness.dart';
import 'smart_test_utils.dart';

const phone = Size(412, 915);

void main() {
  testWidgets('wizard: hero action, branching, back, barcode fix, variants, template, editor', (
    t,
  ) async {
    final db = await pumpApp(t, size: phone);
    expect(find.byKey(const Key('hero-new')), findsOneWidget, reason: 'kept for blank labels');
    await tapKey(t, 'hero-smart');
    expect(find.byKey(const Key('wizard-title')), findsOneWidget);
    expect(find.text('لأي شيء هذا الملصق؟'), findsOneWidget);
    expect(find.byKey(const Key('wizard-back')), findsNothing);
    expect(find.byKey(const Key('wizard-skip')), findsNothing, reason: 'purpose is required');

    await tapKey(t, 'opt-purpose-shelf'); // a choice advances by itself
    expect(find.text('بأي لغة تريد النص؟'), findsOneWidget);
    await tapKey(t, 'wizard-back');
    expect(find.text('لأي شيء هذا الملصق؟'), findsOneWidget);
    await tapKey(t, 'opt-purpose-shelf');
    await tapKey(t, 'opt-language-ar');

    expect(find.text('ما اسم المنتج؟'), findsOneWidget);
    await t.enterText(find.byType(TextField), 'أرز بسمتي');
    await settle(t, 4);
    final preview = find.byKey(const Key('wizard-preview'));
    await t.ensureVisible(preview);
    expect(preview, findsOneWidget);
    await tapKey(t, 'wizard-next');

    expect(find.text('كم السعر؟'), findsOneWidget);
    await t.enterText(find.byType(TextField), '24.5');
    await tapKey(t, 'wizard-next');

    expect(find.text('هل تريد باركود؟'), findsOneWidget);
    await tapKey(t, 'opt-barcode-ean13');
    await t.enterText(find.byType(TextField), '6281000000001');
    await settle(t, 4);
    expect(find.textContaining('رقم التحقق'), findsOneWidget);
    await tapKey(t, 'ans-fix');
    expect(find.text('الرقم صحيح'), findsOneWidget);
    await tapKey(t, 'wizard-next');

    expect(find.text('ما مقاس الملصق؟'), findsOneWidget);
    expect(find.text('اعرض التصميمات'), findsOneWidget, reason: 'last question');
    await tapKey(t, 'opt-size-40x30');
    await tapKey(t, 'wizard-next');

    expect(find.byKey(const Key('wizard-results')), findsOneWidget);
    final cards = find.byWidgetPredicate(
      (w) => w.key is ValueKey<String> && (w.key! as ValueKey<String>).value.startsWith('variant-'),
    );
    expect(cards.evaluate().length, inInclusiveRange(2, 3));
    expect(find.text('الأفضل'), findsOneWidget);

    // The «مقاس أنسب» card sits between the layouts and the actions.
    await t.scrollUntilVisible(
      find.byKey(const Key('wizard-template')),
      200,
      scrollable: find.byType(Scrollable).last,
    );
    await tapKey(t, 'wizard-template');
    expect(find.text('حُفظ في «قوالبي»'), findsOneWidget);
    final saved = await templates(t, db);
    expect(saved, hasLength(1));
    expect(saved.single.document!.meta['generatedBy'], 'wizard');
    expect((saved.single.width, saved.single.height), (4000, 3000));

    await tapKey(t, 'wizard-open');
    expect(find.byKey(const Key('label-canvas')), findsOneWidget);
    await disposeApp(t, db);
  });

  testWidgets('skip takes defaults; shipping asks for an address; sizes remembered', (t) async {
    final db = await pumpApp(
      t,
      size: phone,
      settings: const AppSettings(locale: Locale('en')),
    );
    go(t, '/create');
    await settle(t);
    await tapKey(t, 'opt-purpose-shipping');
    await tapKey(t, 'opt-language-en');
    expect(find.text('Recipient name?'), findsOneWidget);
    await tapKey(t, 'wizard-skip');
    expect(find.text('Address or city'), findsOneWidget);
    await tapKey(t, 'wizard-skip');
    await tapKey(t, 'wizard-skip'); // barcode
    expect(find.text('Label size?'), findsOneWidget);
    expect(find.widgetWithText(TextField, '100'), findsOneWidget, reason: 'shipping default');
    await tapKey(t, 'wizard-next');
    expect(find.byKey(const Key('wizard-results')), findsOneWidget);
    await tapKey(t, 'wizard-print');
    expect(find.text('Print preview'), findsWidgets);
    await disposeApp(t, db);
  });
}
