import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:sls_app/data/db/database.dart';
import 'package:sls_app/data/repositories/settings_repository.dart';
import 'package:sls_app/features/printing/presentation/print_page.dart';
import 'package:sls_core/sls_core.dart';

import '../helpers.dart';
import '../smart/smart_test_utils.dart';
import '../widgets/harness.dart';
import 'scan_test.dart' show openProductEditor;
import 'v040_utils.dart';

/// Seeds d1 and a recovery journal holding [journaled] (written before the
/// app starts, as if the last session closed before autosave).
Future<AppDatabase> seedRecovery(WidgetTester t, LabelDocument journaled) async {
  final db = memoryDb();
  await seedDesign(t, db, productDoc());
  await t.runAsync(
    () => SettingsRepository(db).write(SettingsRepository.recovery, {
      'json': const DocumentCodec().encode(journaled),
      'at': DateTime.utc(2026, 12, 17, 9, 30).toIso8601String(),
    }),
  );
  return db;
}

Future<Object?> journal(WidgetTester t, AppDatabase db) =>
    t.runAsync<Object?>(() => SettingsRepository(db).read(SettingsRepository.recovery));

void main() {
  group('recovery banner', () {
    testWidgets('«استعد التعديل» writes the journaled edit back and opens it', (t) async {
      final db = await seedRecovery(t, productDoc(name: 'حليب معدّل'));
      await pumpApp(t, db: db);
      expect(find.byKey(const Key('recovery-banner')), findsOneWidget);
      expect(find.text('استعادة آخر تعديل غير محفوظ؟'), findsOneWidget);
      expect(find.textContaining('«ملصق رف»'), findsOneWidget);
      await tapKey(t, 'recovery-restore');
      await settle(t);
      expect(find.byKey(const Key('label-canvas')), findsOneWidget);
      expect(textOf((await loadDoc(t, db))!, 'name'), 'حليب معدّل');
      expect(await journal(t, db), isNull);
      await disposeApp(t, db);
    });

    testWidgets('«تجاهل» clears the journal and keeps the stored design', (t) async {
      final db = await seedRecovery(t, productDoc(name: 'حليب معدّل'));
      await pumpApp(t, db: db);
      await tapKey(t, 'recovery-discard');
      expect(find.byKey(const Key('recovery-banner')), findsNothing);
      expect(await journal(t, db), isNull);
      expect(textOf((await loadDoc(t, db))!, 'name'), isEmpty);
      await disposeApp(t, db);
    });

    testWidgets('no banner when the journal matches what was saved', (t) async {
      final db = await seedRecovery(t, productDoc());
      await pumpApp(t, db: db);
      expect(find.byKey(const Key('recovery-banner')), findsNothing);
      expect(await journal(t, db), isNull);
      await disposeApp(t, db);
    });
  });

  group('required-field print block', () {
    testWidgets('print is blocked while a required field is empty', (t) async {
      final db = await openProductEditor(t, FakeScanner(null), doc: productDoc(priceRequired: true));
      await t.tap(find.byKey(const Key('print')));
      await settle(t);
      expect(find.byKey(const Key('required-block')), findsOneWidget);
      expect(find.textContaining('أكمل الحقول المطلوبة قبل الطباعة: سعر'), findsOneWidget);
      await t.tap(find.text('موافق').last);
      await settle(t);
      expect(find.byType(PrintPage), findsNothing);
      expect(find.byKey(const Key('label-canvas')), findsOneWidget);

      // Ctrl+P takes the same path.
      await t.tap(find.byKey(const ValueKey('layer-name')));
      await settle(t);
      await ctrl(t, LogicalKeyboardKey.keyP);
      expect(find.byKey(const Key('required-block')), findsOneWidget);
      await disposeApp(t, db);
    });

    testWidgets('a filled required field lets printing go ahead', (t) async {
      final db = await openProductEditor(
        t,
        FakeScanner(null),
        doc: productDoc(priceRequired: true, price: '5.50 SAR'),
      );
      await t.tap(find.byKey(const Key('print')));
      await settle(t);
      expect(find.byKey(const Key('required-block')), findsNothing);
      expect(find.byType(PrintPage), findsOneWidget);
      await disposeApp(t, db);
    });
  });
}
