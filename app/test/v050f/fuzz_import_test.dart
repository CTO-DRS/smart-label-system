import 'dart:convert';
import 'dart:math';
import 'dart:typed_data';

import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:sls_app/data/backup/backup_service.dart';
import 'package:sls_app/data/repositories/audit_repository.dart';
import 'package:sls_app/features/data/application/data_import_service.dart';
import 'package:sls_app/shared/errors/friendly_error.dart';
import 'package:sls_app/shared/l10n/gen/app_localizations.dart';
import 'package:sls_core/sls_core.dart';
import 'package:sls_import/sls_import.dart';
import 'package:sls_team/sls_team.dart';

import '../helpers.dart';

/// App-level fuzz: whatever file the user opens, the import entry points
/// either work or fail with an error that [friendlyError] turns into an
/// Arabic sentence (no raw codes, no crash), and never hang.
void main() {
  final ar = lookupAppLocalizations(const Locale('ar'));
  final arabic = RegExp('[\u0600-\u06FF]');

  void arabicFailure(String what, Object e) {
    expect(fileProblemOf(e), isNotNull, reason: '$what: ${e.runtimeType} $e');
    final msg = friendlyError(ar, e);
    expect(msg, contains(arabic), reason: what);
    expect(msg, isNot(matches(RegExp(r'[a-z]+[._][a-z]'))), reason: '$what: "$msg"');
  }

  test('every file problem has an Arabic message without codes', () {
    final samples = <Object>[
      ImportException('file.too_large'),
      ImportException('xlsx.corrupt'),
      ImportException('columns.too_many'),
      ImportException('json.no_records'),
      ImportException('xls.not_ole2'),
      SlabelIntegrityException('checksum mismatch for "x"'),
      SlabelIntegrityException('unsupported package format'),
      BackupException('backup is from a newer app version'),
      const SyncBundleException('version'),
      const SyncBundleException('not_bundle'),
      const FormatException('x'),
    ];
    for (final e in samples) {
      expect(friendlyError(ar, e), contains(arabic));
      expect(friendlyError(ar, e), isNot(contains('_')));
    }
    expect(fileProblemOf(StateError('x')), isNull);
  });

  test('data import: random and damaged files by every extension', () {
    final r = Random(2026);
    final names = ['a.csv', 'a.tsv', 'a.txt', 'a.json', 'a.xlsx', 'a.xls', 'a.bin'];
    final heads = <List<int>>[
      [],
      [0x50, 0x4B, 3, 4],
      [0xD0, 0xCF, 0x11, 0xE0, 0xA1, 0xB1, 0x1A, 0xE1],
      [0xEF, 0xBB, 0xBF],
      [0xFF, 0xFE],
    ];
    for (var i = 0; i < 200; i++) {
      final name = names[i % names.length];
      final b = [
        ...heads[i % heads.length],
        ...List.generate(r.nextInt(1500), (_) => r.nextInt(256)),
      ];
      final sw = Stopwatch()..start();
      try {
        DataImportService.parse(name, b);
      } on Object catch (e) {
        arabicFailure('$name #$i', e);
      }
      expect(sw.elapsed, lessThan(const Duration(seconds: 5)));
    }
  });

  test('pasted text: RTL marks, formulas, huge cells', () {
    for (final t in [
      '\u202Eالاسم\tالسعر\n=1+1\t5',
      'a\t${'ع' * 100000}',
      '\uFEFF\uFEFFالاسم\n\u200Fحليب',
      '"' * 5001,
    ]) {
      final r = DataImportService.parseText(t);
      expect(r.columns, isNotEmpty);
    }
  });

  test('backup restore: random, truncated and bit-flipped files are refused in Arabic', () async {
    final db = memoryDb();
    addTearDown(db.close);
    final svc = BackupService(db, AuditRepository(db), clock: steppingClock());
    final good = await svc.export();
    final r = Random(7);
    for (var i = 0; i < 60; i++) {
      final List<int> b = switch (i % 3) {
        0 => List.generate(r.nextInt(2000), (_) => r.nextInt(256)),
        1 => good.sublist(0, r.nextInt(good.length)),
        _ => (Uint8List.fromList(good)..[r.nextInt(good.length)] ^= 1 + r.nextInt(255)),
      };
      try {
        svc.inspect(b);
      } on Object catch (e) {
        arabicFailure('backup #$i', e);
      }
    }
    expect(() => svc.inspect(utf8.encode('{}')), throwsA(isA<BackupException>()));
  });
}
