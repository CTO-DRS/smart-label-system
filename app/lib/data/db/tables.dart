import 'package:drift/drift.dart';

// Phase 0 schema (docs/PHASE0_ENGINEERING_REPORT_AR.md §6).
// Ids are UUID strings; times are stored by drift as unix seconds.
// Lengths in the DB are micrometres (`*_um`) as specified; the document model
// itself uses hundredths of a millimetre (1 hmm = 10 µm).

class Designs extends Table {
  TextColumn get id => text()();
  TextColumn get name => text().withLength(min: 1, max: 200)();

  /// `design` or `template`.
  TextColumn get kind => text().withDefault(const Constant('design'))();
  TextColumn get categoryId => text().nullable().references(TemplateCategories, #id)();
  IntColumn get widthUm => integer()();
  IntColumn get heightUm => integer()();
  TextColumn get documentJson => text()();
  TextColumn get schemaVersion => text()();
  BlobColumn get thumbnail => blob().nullable()();
  TextColumn get checksumSha256 => text()();
  DateTimeColumn get createdAt => dateTime()();
  DateTimeColumn get updatedAt => dateTime()();
  DateTimeColumn get deletedAt => dateTime().nullable()();

  @override
  Set<Column> get primaryKey => {id};
}

class DesignRevisions extends Table {
  IntColumn get id => integer().autoIncrement()();
  TextColumn get designId => text().references(Designs, #id, onDelete: KeyAction.cascade)();
  IntColumn get revisionNo => integer()();
  TextColumn get documentJson => text()();

  /// `autosave` or `manual`.
  TextColumn get reason => text()();
  DateTimeColumn get createdAt => dateTime()();

  @override
  List<Set<Column>> get uniqueKeys => [
    {designId, revisionNo},
  ];
}

class TemplateCategories extends Table {
  TextColumn get id => text()();
  TextColumn get key => text().unique()();
  TextColumn get nameAr => text()();
  TextColumn get nameEn => text()();
  IntColumn get sort => integer().withDefault(const Constant(0))();

  @override
  Set<Column> get primaryKey => {id};
}

class Assets extends Table {
  TextColumn get id => text()();
  TextColumn get sha256 => text().unique()();
  TextColumn get mime => text()();
  BlobColumn get bytes => blob().nullable()();
  TextColumn get path => text().nullable()();
  IntColumn get widthPx => integer().nullable()();
  IntColumn get heightPx => integer().nullable()();

  @override
  Set<Column> get primaryKey => {id};
}

class Printers extends Table {
  TextColumn get id => text()();
  TextColumn get displayName => text()();
  TextColumn get model => text()();

  /// `PrinterLanguage.name`: `epl2` | `zpl` | `raster` | `tspl` | `escpos` |
  /// `cpcl` | `systemDriver`.
  TextColumn get language => text()();

  /// `winspool` | `usb` | `tcp` | `serial` | `system`.
  TextColumn get transport => text()();
  TextColumn get transportParamsJson => text().withDefault(const Constant('{}'))();
  IntColumn get dpi => integer()();
  IntColumn get maxWidthDots => integer()();
  BoolColumn get isDefault => boolean().withDefault(const Constant(false))();

  /// Printer image memory the planner checks labels against (schema v2).
  /// TLP 2844 standard model: 256 KB SRAM.
  IntColumn get imageMemoryBytes => integer().withDefault(const Constant(262144))();

  /// When the user confirmed a test label printed correctly; null =
  /// unverified (schema v3). Changing the language/DPI clears it.
  DateTimeColumn get verifiedAt => dateTime().nullable()();

  /// How the language was suggested, e.g. `driver:TSC*@0.85` (schema v3).
  TextColumn get detectedAs => text().nullable()();

  @override
  Set<Column> get primaryKey => {id};
}

class PrinterProfiles extends Table {
  TextColumn get id => text()();
  TextColumn get printerId => text().references(Printers, #id, onDelete: KeyAction.cascade)();
  TextColumn get name => text()();

  /// `gap` | `blackMark` | `continuous` (`MediaType.name`).
  TextColumn get media => text()();
  IntColumn get widthUm => integer()();
  IntColumn get heightUm => integer()();
  IntColumn get gapUm => integer()();
  IntColumn get speed => integer()();
  IntColumn get density => integer()();
  TextColumn get direction => text()();
  IntColumn get offsetXDots => integer().withDefault(const Constant(0))();
  IntColumn get offsetYDots => integer().withDefault(const Constant(0))();
  DateTimeColumn get calibratedAt => dateTime().nullable()();

  /// Label stock preset the profile started from (schema v3).
  TextColumn get stockPresetId => text().nullable()();

  @override
  Set<Column> get primaryKey => {id};
}

class DataSources extends Table {
  TextColumn get id => text()();
  TextColumn get name => text()();

  /// `csv` | `xlsx` | `json` | `manual` | `local` | `fatoora`.
  TextColumn get type => text()();
  TextColumn get configJson => text().withDefault(const Constant('{}'))();
  TextColumn get columnMapJson => text().withDefault(const Constant('{}'))();
  DateTimeColumn get importedAt => dateTime().nullable()();

  @override
  Set<Column> get primaryKey => {id};
}

class DataRecords extends Table {
  IntColumn get id => integer().autoIncrement()();
  TextColumn get sourceId => text().references(DataSources, #id, onDelete: KeyAction.cascade)();
  IntColumn get rowNo => integer()();
  TextColumn get payloadJson => text()();
  BoolColumn get valid => boolean().withDefault(const Constant(true))();
  TextColumn get errorsJson => text().withDefault(const Constant('[]'))();
}

class Products extends Table {
  TextColumn get id => text()();
  TextColumn get sku => text()();
  TextColumn get nameAr => text()();
  TextColumn get nameEn => text().nullable()();
  IntColumn get priceMinor => integer()();
  TextColumn get currency => text().withLength(min: 3, max: 3)();
  TextColumn get unit => text().nullable()();
  TextColumn get barcode => text().nullable()();
  TextColumn get source => text().withDefault(const Constant('manual'))();
  TextColumn get externalRef => text().nullable()();

  /// Schema v4 (0.4.0 product library): shelf life in days, free notes, an
  /// optional picture (content-addressed asset id) and timestamps.
  IntColumn get expiryDays => integer().nullable()();
  TextColumn get notes => text().nullable()();
  TextColumn get imageAssetId => text().nullable()();
  DateTimeColumn get updatedAt => dateTime().nullable()();

  /// Schema v5 (0.5.0): built-in template (catalog or gallery id) used when
  /// printing this product from the library.
  TextColumn get defaultTemplateId => text().nullable()();

  @override
  Set<Column> get primaryKey => {id};
}

/// Schema v5 (0.5.0): product batches with an expiry date (expiry alerts,
/// GS1 (17)/(10) prefill). Dates are stored as local midnight.
class ProductBatches extends Table {
  TextColumn get id => text()();
  TextColumn get productId => text().references(Products, #id, onDelete: KeyAction.cascade)();
  TextColumn get batchNo => text().nullable()();
  DateTimeColumn get expiry => dateTime()();
  IntColumn get quantity => integer().nullable()();
  DateTimeColumn get createdAt => dateTime()();

  @override
  Set<Column> get primaryKey => {id};
}

class PrintJobs extends Table {
  TextColumn get id => text()();
  TextColumn get designId => text().references(Designs, #id)();
  IntColumn get revisionNo => integer()();
  TextColumn get printerId => text().nullable().references(Printers, #id)();
  TextColumn get profileSnapshotJson => text()();
  TextColumn get sourceId => text().nullable().references(DataSources, #id)();
  IntColumn get recordCount => integer()();
  IntColumn get copies => integer()();

  /// `native` | `hybrid` | `raster`.
  TextColumn get pathUsed => text().nullable()();
  TextColumn get payloadSha256 => text().nullable()();
  TextColumn get status => text()();
  TextColumn get error => text().nullable()();
  DateTimeColumn get createdAt => dateTime()();
  DateTimeColumn get finishedAt => dateTime().nullable()();

  @override
  Set<Column> get primaryKey => {id};
}

class PrintJobItems extends Table {
  IntColumn get id => integer().autoIncrement()();
  TextColumn get jobId => text().references(PrintJobs, #id, onDelete: KeyAction.cascade)();
  IntColumn get recordId => integer().nullable().references(DataRecords, #id)();
  TextColumn get status => text()();
}

/// Append-only: UPDATE and DELETE are blocked by triggers (see database.dart).
class AuditLog extends Table {
  IntColumn get id => integer().autoIncrement()();
  DateTimeColumn get at => dateTime()();
  TextColumn get actor => text()();
  TextColumn get action => text()();
  TextColumn get entity => text()();
  TextColumn get entityId => text().nullable()();
  TextColumn get detailsJson => text().withDefault(const Constant('{}'))();
}

class Consents extends Table {
  IntColumn get id => integer().autoIncrement()();

  /// e.g. `cloud_ai`.
  TextColumn get scope => text()();
  BoolColumn get granted => boolean()();
  DateTimeColumn get at => dateTime()();
}

class IntegrationLinks extends Table {
  IntColumn get id => integer().autoIncrement()();
  TextColumn get system => text()();
  TextColumn get externalId => text()();
  TextColumn get localEntity => text()();
  TextColumn get localId => text()();
  DateTimeColumn get syncedAt => dateTime().nullable()();

  @override
  List<Set<Column>> get uniqueKeys => [
    {system, externalId, localEntity},
  ];
}

class Settings extends Table {
  TextColumn get key => text()();
  TextColumn get valueJson => text()();

  @override
  Set<Column> get primaryKey => {key};
}
