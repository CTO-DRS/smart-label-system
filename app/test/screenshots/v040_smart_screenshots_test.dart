import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:sls_app/app/router.dart';

import '../golden/golden_support.dart';
import '../smart/smart_test_utils.dart';
import '../widgets/harness.dart';
import 'screenshots_test.dart' show dir, shoot;

/// v0.4.0 smart questions + guidance renders. Runs only with SLS_SHOTS_DIR.
void main() {
  setUpAll(loadAppFonts);
  const phone = Size(412, 915), desk = Size(1440, 900);
  final skip = dir == null;

  Future<void> toPrice(WidgetTester t) async {
    await tapKey(t, 'opt-purpose-shelf');
    await tapKey(t, 'opt-language-ar');
    await t.enterText(find.byType(TextField), 'أرز بسمتي فاخر');
    await tapKey(t, 'wizard-next');
    await t.enterText(find.byType(TextField), '24.50');
    await settle(t, 4);
  }

  testWidgets(
    'wizard question with live preview',
    (t) => shoot(t, 'v040_wizard_1', phone, path: Routes.create, before: () => toPrice(t)),
    skip: skip,
  );
  testWidgets(
    'wizard variants',
    (t) => shoot(
      t,
      'v040_wizard_variants',
      desk,
      path: Routes.create,
      before: () async {
        await toPrice(t);
        await tapKey(t, 'wizard-next');
        await tapKey(t, 'opt-barcode-ean13');
        await t.enterText(find.byType(TextField), '6281007031233');
        await tapKey(t, 'wizard-next');
        await tapKey(t, 'wizard-next');
        await t.scrollUntilVisible(find.byKey(const Key('wizard-results')), -200);
      },
    ),
    skip: skip,
  );
  testWidgets(
    'home guide',
    (t) => shoot(
      t,
      'v040_guide_home',
      phone,
      before: () async {
        await t.scrollUntilVisible(
          find.byKey(const Key('checklist')),
          200,
          scrollable: find.byType(Scrollable).first,
        );
        await t.drag(find.byType(Scrollable).first, const Offset(0, 260));
        await settle(t);
      },
    ),
    skip: skip,
  );
  testWidgets(
    'editor coach mark',
    (t) => shoot(
      t,
      'v040_coach_editor',
      desk,
      path: '/editor/d1',
      before: () async {
        await settle(t);
        await t.tap(find.byKey(const Key('coach-show')));
        await settle(t, 4);
      },
    ),
    skip: skip,
  );
}
