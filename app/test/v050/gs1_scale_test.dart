import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:sls_app/data/db/database.dart';
import 'package:sls_app/data/repositories/audit_repository.dart';
import 'package:sls_app/data/repositories/design_repository.dart';
import 'package:sls_app/data/repositories/settings_repository.dart';
import 'package:sls_app/features/expiry/expiry_providers.dart';
import 'package:sls_app/features/gs1/gs1_form.dart';
import 'package:sls_app/features/gs1/scale_page.dart';
import 'package:sls_core/sls_core.dart';

import '../helpers.dart';
import '../smart/smart_test_utils.dart';
import '../widgets/harness.dart';
import 'expiry_test.dart' show ar;

final day = DateTime(2026, 12, 18, 9);

/// Tall enough that the whole page is built (lists build lazily).
const tall = Size(1400, 2000);

Future<List<LabelDocument>> savedDocs(WidgetTester t, AppDatabase db) async {
  final repo = DesignRepository(db, AuditRepository(db));
  final list = (await t.runAsync(() => repo.watchRecent(limit: 5).first))!;
  return [for (final d in list) (await t.runAsync<LabelDocument?>(() => repo.load(d.id)))!];
}

void main() {
  test('buildGs1: valid string, Arabic errors for GTIN, brackets, charset and dates', () {
    expect(
      buildGs1(ar, gtin: '6281007031233', expiry: DateTime(2027, 12, 31), batch: 'L1', today: day),
      (bracketed: '(01)06281007031233(17)271231(10)L1', error: null),
    );
    expect(buildGs1(ar, gtin: '6281007031234').error, ar.gs1ErrGtin);
    expect(buildGs1(ar, gtin: '', batch: 'A(1)').error, ar.gs1ErrBracket);
    expect(buildGs1(ar, gtin: '').error, ar.gs1ErrEmpty);
    expect(buildGs1(ar, gtin: '', batch: 'دفعة').error, ar.gs1ErrCharset('(10)'));
    expect(buildGs1(ar, gtin: '', batch: 'A' * 21).error, ar.gs1ErrLength('(10)'));
    expect(buildGs1(ar, gtin: '', expiry: DateTime(2090), today: day).error, ar.gs1ErrDate);
  });

  test('fieldUnits scales kg or SAR by the layout decimals', () {
    expect(fieldUnits('1.25', 3), 1250);
    expect(fieldUnits('12.5', 2), 1250);
    expect(fieldUnits('-1', 2), isNull);
    expect(fieldUnits('x', 2), isNull);
  });

  testWidgets('GS1 builder: live result, error, DataMatrix label opens in the editor', (t) async {
    final db = await pumpApp(
      t,
      size: tall,
      overrides: [expiryClockProvider.overrideWithValue(() => day)],
    );
    go(t, '/library/gs1');
    await settle(t);
    expect(find.text('منشئ باركود GS1'), findsOneWidget);
    await t.enterText(find.byKey(const Key('gs1-gtin')), '6281007031233');
    await t.enterText(find.byKey(const Key('gs1-expiry')), '2027-12-31');
    await t.enterText(find.byKey(const Key('gs1-batch')), 'L2401');
    await settle(t);
    expect(find.text('(01)06281007031233(17)271231(10)L2401'), findsOneWidget);
    await t.enterText(find.byKey(const Key('gs1-gtin')), '6281007031234');
    await settle(t);
    expect(find.text(ar.gs1ErrGtin), findsOneWidget);
    await t.enterText(find.byKey(const Key('gs1-gtin')), '6281007031233');
    await t.tap(find.text('GS1 DataMatrix'));
    await settle(t);
    await t.tap(find.byKey(const Key('gs1-create')));
    await settle(t, 24);
    final doc = (await savedDocs(t, db)).single;
    final dm = doc.elements.whereType<QrElement>().single;
    expect(dm.symbology, MatrixSymbology.gs1DataMatrix);
    expect(dm.data, '(01)06281007031233(17)271231(10)L2401');
    expect(doc.canvas.width, 4000);
    await disposeApp(t, db);
  });

  testWidgets('scale label: note, user layout validated, code and total, layout saved', (t) async {
    final db = await pumpApp(t, size: tall);
    go(t, '/library/scale');
    await settle(t);
    expect(find.textContaining('يختلف من متجر لآخر'), findsOneWidget);
    expect(find.text(ar.scaleErrPrefix), findsOneWidget, reason: 'no layout is assumed');
    await t.enterText(find.byKey(const Key('scale-prefix')), '21');
    await t.enterText(find.byKey(const Key('scale-item')), '5');
    await t.enterText(find.byKey(const Key('scale-value')), '4');
    await t.enterText(find.byKey(const Key('scale-dec')), '3');
    await settle(t);
    expect(find.text(ar.scaleErrDigits(11)), findsOneWidget);
    await t.enterText(find.byKey(const Key('scale-value')), '5');
    await settle(t);
    expect(find.text(ar.scaleLayoutOk), findsOneWidget);
    await t.enterText(find.byKey(const Key('scale-code')), '12345');
    await t.enterText(find.byKey(const Key('scale-amount')), '1.25');
    await t.enterText(find.byKey(const Key('scale-unit')), '39.99');
    await settle(t);
    const lay = VariableMeasureLayout(
      prefix: '21',
      itemDigits: 5,
      kind: VmValueKind.weight,
      valueDigits: 5,
      decimals: 3,
    );
    expect(find.text(lay.encode('12345', 1250)), findsOneWidget);
    expect(find.text(ar.scaleTotal(formatSar(priceForWeight(1250, 3999)))), findsOneWidget);
    await t.tap(find.byKey(const Key('scale-save')));
    await settle(t);
    final saved = await t.runAsync(() => SettingsRepository(db).read(scaleLayoutKey));
    expect(saved, lay.toJson());
    await t.tap(find.byKey(const Key('scale-create')));
    await settle(t, 24);
    final doc = (await savedDocs(t, db)).single;
    expect(doc.elements.whereType<BarcodeElement>().single.data, lay.encode('12345', 1250));
    await disposeApp(t, db);
  });

  testWidgets('inspector switches a QR element to GS1 DataMatrix with sample data', (t) async {
    final db = memoryDb();
    await t.runAsync(
      () => DesignRepository(db, AuditRepository(db)).create(
        LabelDocument(
          id: 'q1',
          name: 'QR',
          canvas: const LabelCanvas(width: 5000, height: 3000),
          elements: const [
            QrElement(
              ElementCommon(id: 'q', frame: Frame(x: 500, y: 500, width: 2000, height: 2000)),
              data: 'https://example.com',
            ),
          ],
        ),
      ),
    );
    await pumpApp(t, db: db);
    go(t, '/editor/q1');
    await settle(t);
    await t.tap(find.byKey(const ValueKey('layer-q')));
    await settle(t);
    await t.tap(find.text('GS1 DataMatrix'));
    await waitAutosave(t);
    final doc = (await t.runAsync(() => DesignRepository(db, AuditRepository(db)).load('q1')))!;
    final q = doc.elements.single as QrElement;
    expect(q.symbology, MatrixSymbology.gs1DataMatrix);
    expect(q.data, '(01)09501101530003');
    expect(find.textContaining('الرمز مربّع فقط'), findsOneWidget);
    await disposeApp(t, db);
  });
}
