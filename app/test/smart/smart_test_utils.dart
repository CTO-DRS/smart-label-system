import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:sls_app/app/app.dart';
import 'package:sls_app/app/router.dart';
import 'package:sls_app/data/db/database.dart';
import 'package:sls_app/data/repositories/audit_repository.dart';
import 'package:sls_app/data/repositories/design_repository.dart';
import 'package:sls_app/data/repositories/printer_repository.dart';
import 'package:sls_core/sls_core.dart';

import '../widgets/harness.dart';

void go(WidgetTester t, String path) =>
    ProviderScope.containerOf(t.element(find.byType(SlsApp))).read(routerProvider).go(path);

Future<void> seedDoc(WidgetTester t, AppDatabase db, LabelDocument doc, {String kind = 'design'}) =>
    t.runAsync(() => DesignRepository(db, AuditRepository(db)).create(doc, kind: kind));

Future<void> seedPrinter(WidgetTester t, AppDatabase db, PrinterSetup p) =>
    t.runAsync(() => PrinterRepository(db, AuditRepository(db)).save(p));

Future<List<DesignSummary>> templates(WidgetTester t, AppDatabase db) async =>
    (await t.runAsync(() => DesignRepository(db, AuditRepository(db)).watchTemplates().first))!;

LabelDocument arabicDoc({String id = 'd1', String text = 'حليب طازج', List<LabelElement>? extra}) =>
    LabelDocument(
      id: id,
      name: 'ملصق',
      canvas: const LabelCanvas(width: 5000, height: 2500),
      elements: [
        TextElement(
          const ElementCommon(id: 't1', frame: Frame(x: 200, y: 200, width: 3000, height: 800)),
          text: text,
        ),
        ...?extra,
      ],
    );

/// Taps [key] after scrolling it into view and lets the app settle.
Future<void> tapKey(WidgetTester t, String key) async {
  final f = find.byKey(Key(key));
  await t.ensureVisible(f);
  await t.pump();
  await t.tap(f);
  await settle(t);
}
