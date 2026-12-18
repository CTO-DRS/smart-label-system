import 'package:drift/drift.dart';
import 'package:sls_layout/sls_layout.dart';

import 'tables.dart';

part 'database.g.dart';

/// The app's local SQLite database (drift).
///
/// Migration strategy:
/// - [schemaVersion] increases by one for every schema change.
/// - `onUpgrade` runs ordered `if (from < N)` steps, so a device can jump
///   several versions in one launch.
/// - Each released schema is dumped to `app/drift_schemas/` with
///   `dart run drift_dev schema dump`, enabling generated migration tests.
/// - Foreign keys are enabled on every open; integrity is checked in debug.
@DriftDatabase(
  tables: [
    Designs,
    DesignRevisions,
    TemplateCategories,
    Assets,
    Printers,
    PrinterProfiles,
    DataSources,
    DataRecords,
    Products,
    ProductBatches,
    PrintJobs,
    PrintJobItems,
    AuditLog,
    Consents,
    IntegrationLinks,
    Settings,
  ],
)
class AppDatabase extends _$AppDatabase {
  AppDatabase(super.e);

  @override
  int get schemaVersion => 5;

  @override
  MigrationStrategy get migration => MigrationStrategy(
    onCreate: (m) async {
      await m.createAll();
      await _createAuditTriggers();
      await _createIndexes();
      await seedTemplateCategories();
    },
    onUpgrade: (m, from, to) async {
      if (from < 2) {
        // Phase 2: per-printer image memory for the print planner.
        await m.addColumn(printers, printers.imageMemoryBytes);
      }
      if (from < 3) {
        // 0.4.0: printer-agnostic support — verification lock, detection
        // note, label stock preset.
        await m.addColumn(printers, printers.verifiedAt);
        await m.addColumn(printers, printers.detectedAs);
        await m.addColumn(printerProfiles, printerProfiles.stockPresetId);
      }
      if (from < 4) {
        // 0.4.0 product library: shelf life, notes, picture, updated time.
        await m.addColumn(products, products.expiryDays);
        await m.addColumn(products, products.notes);
        await m.addColumn(products, products.imageAssetId);
        await m.addColumn(products, products.updatedAt);
        await customStatement(_productIndexes);
      }
      if (from < 5) {
        // 0.5.0: default template per product, batches with expiry, the
        // gallery's template categories.
        await m.addColumn(products, products.defaultTemplateId);
        await m.createTable(productBatches);
        await customStatement(_batchIndexes);
        await seedTemplateCategories();
      }
    },
    beforeOpen: (details) async {
      await customStatement('PRAGMA foreign_keys = ON');
    },
  );

  Future<void> _createAuditTriggers() async {
    await customStatement('''
      CREATE TRIGGER IF NOT EXISTS audit_log_no_update
      BEFORE UPDATE ON audit_log
      BEGIN SELECT RAISE(ABORT, 'audit_log is append-only'); END;''');
    await customStatement('''
      CREATE TRIGGER IF NOT EXISTS audit_log_no_delete
      BEFORE DELETE ON audit_log
      BEGIN SELECT RAISE(ABORT, 'audit_log is append-only'); END;''');
  }

  static const _productIndexes =
      'CREATE INDEX IF NOT EXISTS idx_products_barcode ON products (barcode)';

  static const _batchIndexes =
      'CREATE INDEX IF NOT EXISTS idx_batches_expiry ON product_batches (expiry)';

  Future<void> _createIndexes() async {
    await customStatement(_productIndexes);
    await customStatement(_batchIndexes);
    await customStatement(
      'CREATE INDEX IF NOT EXISTS idx_designs_updated ON designs (deleted_at, updated_at)',
    );
    await customStatement(
      'CREATE INDEX IF NOT EXISTS idx_revisions_design ON design_revisions (design_id, revision_no)',
    );
    await customStatement(
      'CREATE INDEX IF NOT EXISTS idx_records_source ON data_records (source_id, row_no)',
    );
  }

  /// Inserts the built-in template categories (idempotent).
  Future<void> seedTemplateCategories() async {
    await batch((b) {
      b.insertAll(templateCategories, [
        for (final c in {...TemplateCatalog.categories, ...TemplateGallery.categories})
          TemplateCategoriesCompanion.insert(
            id: 'cat_${c.key}',
            key: c.key,
            nameAr: c.nameAr,
            nameEn: c.nameEn,
            sort: Value(c.sort),
          ),
      ], mode: InsertMode.insertOrIgnore);
    });
  }
}
