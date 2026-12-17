import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:sls_app/data/db/database.dart';
import 'package:sls_app/data/repositories/audit_repository.dart';
import 'package:sls_app/data/repositories/design_repository.dart';
import 'package:sls_app/features/library/application/product_repository.dart';
import 'package:sls_app/features/scan/barcode_scanner.dart';
import 'package:sls_core/sls_core.dart';
import 'package:sls_import/sls_import.dart';

import '../widgets/harness.dart';

/// Scanner that returns [code] without a camera; [calls] counts scans.
class FakeScanner implements BarcodeScanner {
  FakeScanner(this.code, {this.available = true});
  String? code;
  @override
  final bool available;
  int calls = 0;

  @override
  Future<String?> scan(BuildContext context) async {
    calls++;
    return code;
  }
}

const milkCode = '6281007031233';

ProductRepository products(AppDatabase db) => ProductRepository(db, AuditRepository(db));
DesignRepository designs(AppDatabase db) => DesignRepository(db, AuditRepository(db));

/// Seeds a product. Call before the app is pumped: a write made while a
/// page watches the products table does not finish inside runAsync.
Future<String> seedProduct(
  WidgetTester t,
  AppDatabase db, {
  String name = 'حليب طازج',
  String? barcode = milkCode,
  int priceMinor = 550,
  String sku = 'M-1',
}) async => (await t.runAsync(
  () => products(db).save(
    ProductRecord(name: name, barcode: barcode, priceMinor: priceMinor, sku: sku),
  ),
))!;

Future<List<ProductRecord>> allProducts(WidgetTester t, AppDatabase db) async =>
    (await t.runAsync(() => products(db).all()))!;

Future<LabelDocument?> loadDoc(WidgetTester t, AppDatabase db, [String id = 'd1']) =>
    t.runAsync<LabelDocument?>(() => designs(db).load(id));

Future<void> seedDesign(WidgetTester t, AppDatabase db, LabelDocument doc) =>
    t.runAsync(() => designs(db).create(doc));

/// A shelf label whose elements are named like product fields: «الاسم»
/// (text), «السعر» (text, optionally required) and «باركود» (EAN-13).
LabelDocument productDoc({
  String id = 'd1',
  bool priceRequired = false,
  String price = '',
  String name = '',
}) => LabelDocument(
  id: id,
  name: 'ملصق رف',
  canvas: const LabelCanvas(width: 5000, height: 3000),
  elements: [
    TextElement(
      const ElementCommon(
        id: 'name',
        name: 'اسم',
        frame: Frame(x: 200, y: 100, width: 4000, height: 700),
      ),
      text: name,
    ),
    TextElement(
      const ElementCommon(
        id: 'price',
        name: 'سعر',
        frame: Frame(x: 200, y: 900, width: 2000, height: 600),
      ),
      text: price,
      required: priceRequired,
    ),
    const BarcodeElement(
      ElementCommon(
        id: 'code',
        name: 'باركود',
        frame: Frame(x: 200, y: 1700, width: 3500, height: 1100),
      ),
      symbology: BarcodeSymbology.ean13,
      data: '0000000000000',
    ),
  ],
);

String textOf(LabelDocument d, String id) =>
    (d.elements.firstWhere((e) => e.id == id) as TextElement).text;

/// Presses Ctrl+[key] (read by HardwareKeyboard handlers and Shortcuts).
Future<void> ctrl(WidgetTester t, LogicalKeyboardKey key) async {
  await t.sendKeyDownEvent(LogicalKeyboardKey.controlLeft);
  await t.sendKeyEvent(key);
  await t.sendKeyUpEvent(LogicalKeyboardKey.controlLeft);
  await settle(t);
}

/// Presses [key] while [modifier] is held.
Future<void> withKey(WidgetTester t, LogicalKeyboardKey modifier, LogicalKeyboardKey key) async {
  await t.sendKeyDownEvent(modifier);
  await t.sendKeyEvent(key);
  await t.sendKeyUpEvent(modifier);
  await settle(t);
}
