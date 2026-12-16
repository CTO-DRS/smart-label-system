import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:sls_app/app/app.dart';
import 'package:sls_app/app/app_settings.dart';
import 'package:sls_app/data/repositories/audit_repository.dart';
import 'package:sls_app/data/repositories/design_repository.dart';
import 'package:sls_layout/sls_layout.dart';

import '../widgets/harness.dart';

/// Home (phone size, Arabic) in light and dark, with one recent design so
/// the hero shows a real label on the paper roll.
void main() {
  for (final mode in [ThemeMode.light, ThemeMode.dark]) {
    testWidgets('home ${mode.name}', (t) async {
      final db = await pumpApp(
        t,
        size: const Size(412, 915),
        settings: AppSettings(themeMode: mode),
      );
      await t.runAsync(
        () => DesignRepository(
          db,
          AuditRepository(db),
        ).create(TemplateCatalog.byId('price_40x30')!.instantiate(id: 'g1', name: 'سعر الحليب')),
      );
      for (var i = 0; i < 3; i++) {
        await settle(t);
      }
      await expectLater(find.byType(SlsApp), matchesGoldenFile('goldens/home_${mode.name}.png'));
      await disposeApp(t, db);
    });
  }
}
