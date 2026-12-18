import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import '../v050/thermal_preview_test.dart' show openThermal;
import '../widgets/harness.dart';

/// «معاينة حرارية» (phone size, Arabic) for a hybrid label with one part
/// cut by the stock edge.
void main() {
  testWidgets('thermal preview', (t) async {
    final db = await openThermal(t, clipped: true);
    await expectLater(
      find.byKey(const Key('thermal-preview')),
      matchesGoldenFile('goldens/thermal_preview.png'),
    );
    await disposeApp(t, db);
  });
}
