import 'package:flutter_test/flutter_test.dart';
import 'package:sls_app/data/db/database.dart';

import '../helpers.dart';

void main() {
  late AppDatabase db;
  setUp(() => db = memoryDb());
  tearDown(() => db.close());

  test('creates every Phase 0 table', () async {
    final rows = await db.customSelect("SELECT name FROM sqlite_master WHERE type='table'").get();
    final names = rows.map((r) => r.read<String>('name')).toSet();
    expect(
      names,
      containsAll([
        'designs',
        'design_revisions',
        'template_categories',
        'assets',
        'printers',
        'printer_profiles',
        'data_sources',
        'data_records',
        'products',
        'print_jobs',
        'print_job_items',
        'audit_log',
        'consents',
        'integration_links',
        'settings',
      ]),
    );
  });

  test('seeds the catalog and gallery template categories idempotently', () async {
    await db.seedTemplateCategories();
    final cats = await db.select(db.templateCategories).get();
    expect(cats.map((c) => c.key).toSet(), {
      'product',
      'price',
      'inventory',
      'barcode',
      'shipping',
      'shelf',
      'food',
      'pharmacy',
      'asset',
      'scale',
      'jewelry',
      'clothing',
      'menu',
      'gs1',
    });
  });

  test('audit_log is append-only (UPDATE/DELETE blocked by triggers)', () async {
    await db
        .into(db.auditLog)
        .insert(AuditLogCompanion.insert(at: DateTime.now(), actor: 'a', action: 'x', entity: 'e'));
    expect(() => db.customStatement("UPDATE audit_log SET action = 'y'"), throwsA(anything));
    expect(() => db.customStatement('DELETE FROM audit_log'), throwsA(anything));
    expect(await db.select(db.auditLog).get(), hasLength(1));
  });

  test('foreign keys are enforced', () async {
    final fk = await db.customSelect('PRAGMA foreign_keys').getSingle();
    expect(fk.data.values.first, 1);
    expect(
      () => db.customStatement(
        "INSERT INTO design_revisions (design_id, revision_no, document_json, reason, created_at) VALUES ('missing', 1, '{}', 'manual', 0)",
      ),
      throwsA(anything),
    );
  });
}
