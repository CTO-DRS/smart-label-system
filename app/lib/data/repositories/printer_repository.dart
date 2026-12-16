import 'dart:convert';

import 'package:drift/drift.dart';
import 'package:sls_printing/sls_printing.dart';

import '../db/database.dart' hide PrinterProfile;
import '../db/database.dart' as db show PrinterProfile;
import 'audit_repository.dart';

/// A configured printer with its media profile (one profile per printer in
/// Phase 2; the table allows more later).
class PrinterSetup {
  const PrinterSetup(
    this.info,
    this.profile, {
    this.isDefault = false,
    this.verifiedAt,
    this.detectedAs,
    this.stockPresetId,
  });
  final PrinterInfo info;
  final PrinterProfile profile;
  final bool isDefault;

  /// Set when the user confirmed that the test label printed correctly with
  /// this language/DPI/size ("locked"); null = unverified.
  final DateTime? verifiedAt;

  /// How the language was suggested (`source:pattern@confidence`).
  final String? detectedAs;

  /// Label stock preset the profile started from.
  final String? stockPresetId;

  bool get isVerified => verifiedAt != null;

  PrinterSetup copyWith({PrinterProfile? profile, bool? isDefault, DateTime? verifiedAt}) =>
      PrinterSetup(
        info,
        profile ?? this.profile,
        isDefault: isDefault ?? this.isDefault,
        verifiedAt: verifiedAt ?? this.verifiedAt,
        detectedAs: detectedAs,
        stockPresetId: stockPresetId,
      );
}

/// Stores printers and their profiles. Units: the DB keeps µm for sizes,
/// the models use hmm (0.01 mm).
class PrinterRepository {
  PrinterRepository(this._db, this._audit);

  final AppDatabase _db;
  final AuditRepository _audit;

  Stream<List<PrinterSetup>> watchAll() {
    final q = _db.select(_db.printers).join([
      leftOuterJoin(_db.printerProfiles, _db.printerProfiles.printerId.equalsExp(_db.printers.id)),
    ])..orderBy([OrderingTerm.asc(_db.printers.displayName)]);
    return q.watch().map(
      (rows) => [
        for (final r in rows)
          if (r.readTableOrNull(_db.printerProfiles) case final p?)
            _setup(r.readTable(_db.printers), p),
      ],
    );
  }

  Future<List<PrinterSetup>> all() => watchAll().first;

  Future<PrinterSetup?> get(String printerId) async {
    final list = await all();
    for (final s in list) {
      if (s.info.id == printerId) return s;
    }
    return null;
  }

  Future<PrinterSetup?> defaultPrinter() async {
    final list = await all();
    if (list.isEmpty) return null;
    return list.firstWhere((s) => s.isDefault, orElse: () => list.first);
  }

  /// Inserts or replaces a printer and its profile in one transaction.
  Future<void> save(PrinterSetup s) => _db.transaction(() async {
    final i = s.info, p = s.profile;
    if (s.isDefault) {
      await _db.update(_db.printers).write(const PrintersCompanion(isDefault: Value(false)));
    }
    await _db
        .into(_db.printers)
        .insertOnConflictUpdate(
          PrintersCompanion.insert(
            id: i.id,
            displayName: i.displayName,
            model: i.model,
            language: i.language.name,
            transport: i.transport.name,
            transportParamsJson: Value(jsonEncode(i.transportParams)),
            dpi: i.dpi,
            maxWidthDots: i.maxWidthDots,
            isDefault: Value(s.isDefault),
            imageMemoryBytes: Value(i.imageMemoryBytes),
            verifiedAt: Value(s.verifiedAt),
            detectedAs: Value(s.detectedAs),
          ),
        );
    await (_db.delete(_db.printerProfiles)..where((t) => t.printerId.equals(i.id))).go();
    await _db
        .into(_db.printerProfiles)
        .insert(
          PrinterProfilesCompanion.insert(
            id: p.id,
            printerId: i.id,
            name: p.name,
            media: p.media.name,
            widthUm: p.widthHmm * 10,
            heightUm: p.heightHmm * 10,
            gapUm: p.gapHmm * 10,
            speed: p.speed,
            density: p.density,
            direction: p.direction.name,
            offsetXDots: Value(p.offsetXDots),
            offsetYDots: Value(p.offsetYDots),
            stockPresetId: Value(s.stockPresetId),
          ),
        );
    await _audit.append('printer.save', 'printer', i.id, {
      'transport': i.transport.name,
      'language': i.language.name,
      'verified': s.isVerified,
    });
  });

  Future<void> delete(String printerId) => _db.transaction(() async {
    await (_db.delete(_db.printers)..where((t) => t.id.equals(printerId))).go();
    await _audit.append('printer.delete', 'printer', printerId);
  });

  /// Locks ([at] set) or unlocks (null) the printer's verified profile.
  Future<void> markVerified(String printerId, DateTime? at) => _db.transaction(() async {
    await (_db.update(
      _db.printers,
    )..where((t) => t.id.equals(printerId))).write(PrintersCompanion(verifiedAt: Value(at)));
    await _audit.append(at == null ? 'printer.unverify' : 'printer.verify', 'printer', printerId);
  });

  Future<void> markCalibrated(String profileId, DateTime at) => (_db.update(
    _db.printerProfiles,
  )..where((t) => t.id.equals(profileId))).write(PrinterProfilesCompanion(calibratedAt: Value(at)));

  static PrinterSetup _setup(Printer r, db.PrinterProfile p) {
    final params = (jsonDecode(r.transportParamsJson) as Map).map(
      (k, v) => MapEntry(k as String, v.toString()),
    );
    final info = PrinterInfo(
      id: r.id,
      displayName: r.displayName,
      model: r.model,
      language: PrinterLanguage.values.byName(r.language),
      transport: TransportKind.values.byName(r.transport),
      transportParams: params,
      dpi: r.dpi,
      maxWidthDots: r.maxWidthDots,
      imageMemoryBytes: r.imageMemoryBytes,
    );
    final profile = PrinterProfile(
      id: p.id,
      printerId: r.id,
      name: p.name,
      media: MediaType.values.byName(p.media),
      widthHmm: p.widthUm ~/ 10,
      heightHmm: p.heightUm ~/ 10,
      gapHmm: p.gapUm ~/ 10,
      speed: p.speed,
      density: p.density,
      direction: PrintDirection.values.byName(p.direction),
      offsetXDots: p.offsetXDots,
      offsetYDots: p.offsetYDots,
    );
    return PrinterSetup(
      info,
      profile,
      isDefault: r.isDefault,
      verifiedAt: r.verifiedAt,
      detectedAs: r.detectedAs,
      stockPresetId: p.stockPresetId,
    );
  }
}
