import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_riverpod/misc.dart' show Override;
import 'package:flutter_test/flutter_test.dart';
import 'package:sls_app/app/app.dart';
import 'package:sls_app/app/app_settings.dart';
import 'package:sls_app/app/providers.dart';
import 'package:sls_app/app/router.dart';
import 'package:sls_app/data/db/database.dart';
import 'package:sls_app/data/repositories/audit_repository.dart';
import 'package:sls_app/data/repositories/data_source_repository.dart';
import 'package:sls_app/data/repositories/design_repository.dart';
import 'package:sls_app/data/repositories/printer_repository.dart';
import 'package:sls_app/features/data/application/data_import_service.dart';
import 'package:sls_app/features/printing/application/printer_discovery.dart';
import 'package:sls_layout/sls_layout.dart';

import '../golden/golden_support.dart';
import '../helpers.dart';
import '../printing/fakes.dart';
import '../widgets/harness.dart';

/// Real renders of the app for the Phase 3 report. Runs only when
/// SLS_SHOTS_DIR is set: `SLS_SHOTS_DIR=/abs/dir flutter test test/screenshots`.
final dir = Platform.environment['SLS_SHOTS_DIR'];

const table =
    'name_ar\tname_en\tprice\tbarcode\tsku\n'
    'حليب طازج\tFresh milk\t5.50\t6281007031233\tM-1\n'
    'خبز بر\tBrown bread\t2\t6281007031233\tB-2\n'
    'تمر سكري\tSukkari dates\t18.75\t6281007031233\tD-3';

Future<(AppDatabase, String)> seed() async {
  final db = memoryDb();
  final audit = AuditRepository(db);
  final designs = DesignRepository(db, audit);
  await PrinterRepository(db, audit).save(tcpPrinter());
  await designs.create(
    TemplateCatalog.byId('product_58x40')!.instantiate(id: 'd1', name: 'ملصق منتج 58×40'),
  );
  await designs.create(
    TemplateCatalog.byId('price_40x30')!.instantiate(id: 'd2', name: 'سعر الرف 40×30'),
  );
  final src = await DataSourceRepository(
    db,
    audit,
  ).save('منتجات الألبان', DataImportService.parseText(table));
  return (db, src);
}

Future<void> shoot(
  WidgetTester t,
  String name,
  Size size, {
  ThemeMode mode = ThemeMode.light,
  String? path,
  Future<void> Function()? before,
  List<Override> overrides = const [],
  Future<void> Function(AppDatabase db)? seedMore,
  AppSettings? settings,
}) async {
  t.view.physicalSize = size * 2;
  t.view.devicePixelRatio = 2;
  addTearDown(t.view.reset);
  final (db, src) = (await t.runAsync(seed))!;
  if (seedMore != null) await t.runAsync(() => seedMore(db));
  await t.pumpWidget(
    ProviderScope(
      overrides: [
        databaseProvider.overrideWithValue(db),
        initialSettingsProvider.overrideWithValue(settings ?? AppSettings(themeMode: mode)),
        ...overrides,
      ],
      child: const SlsApp(),
    ),
  );
  await settle(t);
  if (path != null) {
    ProviderScope.containerOf(
      t.element(find.byType(SlsApp)),
    ).read(routerProvider).go(path.replaceAll('{src}', src));
  }
  for (var i = 0; i < 6; i++) {
    await settle(t);
  }
  if (before != null) await before();
  goldenFileComparator = LocalFileComparator(Uri.file('$dir/x.dart'));
  autoUpdateGoldenFiles = true;
  await expectLater(find.byType(SlsApp), matchesGoldenFile('$name.png'));
  autoUpdateGoldenFiles = false;
  await disposeApp(t, db);
}

void main() {
  setUpAll(loadAppFonts);
  const phone = Size(412, 915), desk = Size(1440, 900);
  final skip = dir == null;

  testWidgets('home light', (t) => shoot(t, 'home_light', phone), skip: skip);
  testWidgets('home dark', (t) => shoot(t, 'home_dark', phone, mode: ThemeMode.dark), skip: skip);
  testWidgets('home desktop', (t) => shoot(t, 'home_desktop', desk), skip: skip);
  testWidgets(
    'editor',
    (t) => shoot(
      t,
      'editor',
      desk,
      path: '/editor/d1',
      before: () async {
        await t.tap(
          find.descendant(of: find.byType(ListTile).at(3), matching: find.byType(Text)).first,
        );
        await settle(t);
      },
    ),
    skip: skip,
  );
  testWidgets('printers', (t) => shoot(t, 'printers', desk, path: Routes.printers), skip: skip);
  testWidgets(
    'v040 printers add (fake scanner)',
    (t) => shoot(
      t,
      'v040_printers',
      phone,
      path: '/printers/add',
      overrides: [
        printerScannerProvider.overrideWithValue(const FakeScanner(sampleWindowsPrinters)),
      ],
      before: () async {
        for (
          var i = 0;
          i < 20 && find.byKey(const Key('found-TSC TE200')).evaluate().isEmpty;
          i++
        ) {
          await settle(t, 4);
        }
        expect(find.byKey(const Key('found-TSC TE200')), findsOneWidget);
      },
    ),
    skip: skip,
  );
  testWidgets('batch', (t) => shoot(t, 'batch', desk, path: '/batch/d1?source={src}'), skip: skip);
  testWidgets(
    'assistant',
    (t) => shoot(
      t,
      'assistant',
      phone,
      mode: ThemeMode.dark,
      path: '${Routes.assistant}?q=صمم ملصق 50 في 30 مم فيه الاسم والسعر وباركود',
    ),
    skip: skip,
  );
}
