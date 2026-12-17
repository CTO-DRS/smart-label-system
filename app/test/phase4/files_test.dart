import 'dart:io';
import 'dart:typed_data';

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:sls_app/app/router.dart';
import 'package:sls_app/app/app_settings.dart';
import 'package:sls_app/app/bootstrap.dart';
import 'package:sls_app/data/backup/file_store.dart';
import 'package:sls_app/data/repositories/asset_repository.dart';
import 'package:sls_app/data/repositories/audit_repository.dart';
import 'package:sls_app/data/repositories/design_repository.dart';
import 'package:sls_app/features/data/application/data_import_service.dart';
import 'package:sls_app/features/designs/design_service.dart';
import 'package:sls_app/shared/files/file_access.dart';
import 'package:sls_core/sls_core.dart';
import 'package:sls_import/sls_import.dart';

import '../helpers.dart';
import '../widgets/harness.dart';
import 'fakes.dart';

const _en = AppSettings(locale: Locale('en'));
final _xls = File('../packages/sls_import/test/fixtures/products.xls');

LabelDocument _doc(String id) => LabelDocument(
  id: id,
  name: 'Shelf $id',
  canvas: const LabelCanvas(width: 5000, height: 2500),
  elements: [
    TextElement(
      ElementCommon(id: 't', frame: const Frame(x: 100, y: 100, width: 3000, height: 600)),
      text: 'Tea',
    ),
  ],
);

void main() {
  group('NativeFileAccess fallbacks (no platform dialog in tests)', () {
    late Directory tmp;
    setUp(() => tmp = Directory.systemTemp.createTempSync('sls_fa'));
    tearDown(() => tmp.deleteSync(recursive: true));

    test('Android: save goes to the app folder', () async {
      final fa = NativeFileAccess(FileStore(tmp), android: true);
      final s = await fa.save(
        suggestedName: 'a.slabel',
        label: 'x',
        extensions: const ['slabel'],
        bytes: Uint8List.fromList([1, 2, 3]),
        folder: 'exports',
      );
      expect(s!.usedDialog, isFalse);
      expect(File(s.path).readAsBytesSync(), [1, 2, 3]);
      expect(s.path, contains('exports'));
    });

    testWidgets('desktop without the plugin: open reports PickerUnavailable, save falls back', (
      t,
    ) async {
      final fa = NativeFileAccess(FileStore(tmp), android: false);
      await t.runAsync(() async {
        await expectLater(
          fa.open(label: 'x', extensions: const ['slabel']),
          throwsA(isA<PickerUnavailable>()),
        );
        final s = await fa.save(
          suggestedName: 'b.slbackup',
          label: 'x',
          extensions: const ['slbackup'],
          bytes: Uint8List.fromList([9]),
          folder: 'backups',
        );
        expect(s!.usedDialog, isFalse);
        expect(File(s.path).existsSync(), isTrue);
      });
    });
  });

  group('data import by type', () {
    test('legacy .xls is detected by content, a fake .xls is rejected', () {
      final r = DataImportService.parse('products.xls', _xls.readAsBytesSync());
      expect(r.format, ImportFormat.xls);
      expect(r.rows.first.values['الاسم'], 'حليب المراعي 1 لتر');
      // Named .xlsx but really an old .xls: content wins.
      expect(DataImportService.parse('x.xlsx', _xls.readAsBytesSync()).format, ImportFormat.xls);
      expect(
        () => DataImportService.parse('x.xls', 'a,b\n1,2'.codeUnits),
        throwsA(isA<ImportException>().having((e) => e.code, 'code', 'xls.not_ole2')),
      );
    });
  });

  testWidgets('home import opens the picker and imports a .slabel as a new design', (t) async {
    final fake = FakeFileAccess();
    final db = memoryDb();
    final bytes = await t.runAsync(() async {
      final svc = DesignService(
        DesignRepository(db, AuditRepository(db)),
        AssetRepository(db),
        null,
      );
      await svc.createDocument(_doc('src'));
      return (await svc.encodeSlabel('src')).bytes;
    });
    fake.toOpen = PickedFile('shelf.slabel', bytes!);
    await pumpApp(
      t,
      db: db,
      settings: _en,
      overrides: [fileAccessProvider.overrideWithValue(fake)],
    );
    GoRouter.of(t.element(find.byType(Scaffold).first)).go(Routes.templates);
    await settle(t);
    await t.tap(find.byKey(const Key('import-slabel')));
    await settle(t);
    expect(fake.opened.single, ['slabel']);
    expect(find.byKey(const Key('label-canvas')), findsOneWidget, reason: 'editor opened');
    final all = await t.runAsync(() => db.select(db.designs).get());
    expect(all!.length, 2, reason: 'imported with a fresh id');
    await disposeApp(t, db);
  });

  testWidgets('editor export saves the .slabel through the save dialog', (t) async {
    final fake = FakeFileAccess();
    final db = memoryDb();
    await t.runAsync(() => DesignRepository(db, AuditRepository(db)).create(_doc('e1')));
    await pumpApp(
      t,
      db: db,
      settings: _en,
      size: const Size(1400, 3200),
      overrides: [fileAccessProvider.overrideWithValue(fake)],
    );
    await scrollHomeTo(t, find.byKey(const ValueKey('design-e1')));
    await t.tap(find.byKey(const ValueKey('design-e1')));
    await settle(t);
    await t.tap(find.byType(PopupMenuButton<String>).last);
    await settle(t);
    await t.tap(find.text('Export .slabel'));
    await settle(t);
    final s = fake.saved.single;
    expect(s.name, endsWith('.slabel'));
    expect(const SlabelPackage().decode(s.bytes).document.name, 'Shelf e1');
    expect(find.textContaining('/picked/'), findsOneWidget);
    await disposeApp(t, db);
  });

  testWidgets('backup export and restore go through the file dialogs', (t) async {
    final fake = FakeFileAccess();
    final db = memoryDb();
    await t.runAsync(() => DesignRepository(db, AuditRepository(db)).create(_doc('b1')));
    await pumpApp(
      t,
      db: db,
      settings: _en,
      overrides: [fileAccessProvider.overrideWithValue(fake)],
    );
    GoRouter.of(t.element(find.byType(Scaffold).first)).go(Routes.settings);
    await settle(t);
    await t.ensureVisible(find.text('Export backup'));
    await settle(t);
    await t.tap(find.text('Export backup'));
    await settle(t);
    expect(fake.saved.single.name, endsWith('.slbackup'));
    fake.toOpen = PickedFile('x.slbackup', fake.saved.single.bytes);
    await t.ensureVisible(find.text('Restore backup'));
    await t.tap(find.text('Restore backup'));
    await settle(t);
    expect(fake.opened.last, ['slbackup']);
    await t.tap(find.text('OK'));
    await settle(t);
    final all = await t.runAsync(() => db.select(db.designs).get());
    expect(all!.map((d) => d.id), ['b1']);
    await disposeApp(t, db);
  });

  test('a .slabel given on the command line is imported at launch', () async {
    final db = memoryDb();
    final svc = DesignService(DesignRepository(db, AuditRepository(db)), AssetRepository(db), null);
    await svc.createDocument(_doc('cli'));
    final tmp = Directory.systemTemp.createTempSync('sls_cli');
    final f = File('${tmp.path}/x.slabel')..writeAsBytesSync((await svc.encodeSlabel('cli')).bytes);
    final id = await openLaunchFile(db, ['--flag', f.path]);
    expect(id, isNotNull);
    expect((await DesignRepository(db, AuditRepository(db)).load(id!))!.name, 'Shelf cli');
    expect(await openLaunchFile(db, ['${tmp.path}/missing.slabel']), isNull);
    expect(await openLaunchFile(db, const []), isNull);
    tmp.deleteSync(recursive: true);
    await db.close();
  });
}
