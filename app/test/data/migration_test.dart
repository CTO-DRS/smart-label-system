import 'package:drift_dev/api/migrations_native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:sls_app/data/db/database.dart';

import '../generated_migrations/schema.dart';

void main() {
  late SchemaVerifier verifier;
  setUpAll(() => verifier = SchemaVerifier(GeneratedHelper()));

  test('v1 -> v4 adds printers.image_memory_bytes (default 256 KB) and keeps rows', () async {
    final schema = await verifier.schemaAt(1);
    schema.rawDatabase.execute(
      "INSERT INTO printers (id, display_name, model, language, transport, transport_params_json, "
      "dpi, max_width_dots, is_default) VALUES ('p1','TLP','TLP 2844','epl2','usb','{}',203,832,0)",
    );
    final db = AppDatabase(schema.newConnection());
    await verifier.migrateAndValidate(db, 5);
    final p = await db.select(db.printers).getSingle();
    expect(p.imageMemoryBytes, 262144);
    expect(p.verifiedAt, isNull);
    expect(p.displayName, 'TLP');
    await db.close();
  });

  test(
    'v2 -> v4 adds verification, detection and stock preset columns (null) and keeps rows',
    () async {
      final schema = await verifier.schemaAt(2);
      schema.rawDatabase.execute(
        "INSERT INTO printers (id, display_name, model, language, transport, transport_params_json, "
        "dpi, max_width_dots, is_default, image_memory_bytes) "
        "VALUES ('p1','TLP','TLP 2844','epl2','usb','{}',203,832,1,131072)",
      );
      schema.rawDatabase.execute(
        "INSERT INTO printer_profiles (id, printer_id, name, media, width_um, height_um, gap_um, "
        "speed, density, direction, offset_x_dots, offset_y_dots) "
        "VALUES ('pp1','p1','50x25','gap',50000,25000,3000,3,8,'topFirst',0,0)",
      );
      final db = AppDatabase(schema.newConnection());
      await verifier.migrateAndValidate(db, 5);
      final p = await db.select(db.printers).getSingle();
      expect(
        (p.verifiedAt, p.detectedAs, p.imageMemoryBytes, p.isDefault),
        (null, null, 131072, true),
      );
      final pp = await db.select(db.printerProfiles).getSingle();
      expect((pp.stockPresetId, pp.widthUm), (null, 50000));
      await db.close();
    },
  );

  test('v3 -> v4 adds product library columns (null) and keeps products', () async {
    final schema = await verifier.schemaAt(3);
    schema.rawDatabase.execute(
      "INSERT INTO products (id, sku, name_ar, price_minor, currency, barcode, source) "
      "VALUES ('pr1','A1','أرز',2450,'SAR','6281007031233','manual')",
    );
    final db = AppDatabase(schema.newConnection());
    await verifier.migrateAndValidate(db, 5);
    final p = await db.select(db.products).getSingle();
    expect((p.nameAr, p.priceMinor, p.barcode), ('أرز', 2450, '6281007031233'));
    expect((p.expiryDays, p.notes, p.imageAssetId, p.updatedAt), (null, null, null, null));
    await db.close();
  });

  test('v4 -> v5 adds default template, batches table and gallery categories', () async {
    final schema = await verifier.schemaAt(4);
    schema.rawDatabase.execute(
      "INSERT INTO products (id, sku, name_ar, price_minor, currency, source) "
      "VALUES ('pr1','A1','تمر',3000,'SAR','manual')",
    );
    final db = AppDatabase(schema.newConnection());
    await verifier.migrateAndValidate(db, 5);
    final p = await db.select(db.products).getSingle();
    expect((p.nameAr, p.defaultTemplateId), ('تمر', null));
    await db.into(db.productBatches).insert(
      ProductBatchesCompanion.insert(
        id: 'b1',
        productId: 'pr1',
        expiry: DateTime(2027, 1, 31),
        createdAt: DateTime(2026, 12, 18),
      ),
    );
    expect(await db.select(db.productBatches).get(), hasLength(1));
    final cats = await db.select(db.templateCategories).get();
    expect(cats.map((c) => c.key), containsAll(['food', 'scale', 'gs1', 'price']));
    await db.close();
  });
}
