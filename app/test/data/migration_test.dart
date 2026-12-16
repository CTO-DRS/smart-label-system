import 'package:drift_dev/api/migrations_native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:sls_app/data/db/database.dart';

import '../generated_migrations/schema.dart';

void main() {
  late SchemaVerifier verifier;
  setUpAll(() => verifier = SchemaVerifier(GeneratedHelper()));

  test('v1 -> v2 adds printers.image_memory_bytes (default 256 KB) and keeps rows', () async {
    final schema = await verifier.schemaAt(1);
    schema.rawDatabase.execute(
      "INSERT INTO printers (id, display_name, model, language, transport, transport_params_json, "
      "dpi, max_width_dots, is_default) VALUES ('p1','TLP','TLP 2844','epl2','usb','{}',203,832,0)",
    );
    final db = AppDatabase(schema.newConnection());
    await verifier.migrateAndValidate(db, 2);
    final p = await db.select(db.printers).getSingle();
    expect(p.imageMemoryBytes, 262144);
    expect(p.displayName, 'TLP');
    await db.close();
  });
}
