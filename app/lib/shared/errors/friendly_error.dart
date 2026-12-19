import 'package:sls_core/sls_core.dart' show SlabelIntegrityException;
import 'package:sls_import/sls_import.dart' show ImportException;
import 'package:sls_team/sls_team.dart' show SyncBundleException;

import '../../data/backup/backup_service.dart' show BackupException;
import '../l10n/gen/app_localizations.dart';

/// What went wrong with a file the user opened, in plain words.
enum FileProblem { tooLarge, damaged, unsupported, noData, tooManyColumns, newer, checksum }

/// Classifies the parser errors (importers, `.slabel`, backup, sync bundle).
/// `null` for errors that are not about a file's contents.
FileProblem? fileProblemOf(Object e) {
  if (e is ImportException) {
    return switch (e.code) {
      'file.too_large' || 'xlsx.part_too_large' => FileProblem.tooLarge,
      'columns.too_many' => FileProblem.tooManyColumns,
      'json.no_records' || 'xlsx.no_sheets' || 'xlsx.sheet_missing' => FileProblem.noData,
      'xls.not_ole2' || 'xlsx.not_zip' || 'xlsx.no_workbook' => FileProblem.unsupported,
      _ => FileProblem.damaged,
    };
  }
  final reason = switch (e) {
    SlabelIntegrityException(:final reason) => reason,
    BackupException(:final reason) => reason,
    SyncBundleException(:final code) => code,
    FormatException() => 'malformed',
    _ => null,
  };
  if (reason == null) return null;
  if (reason.contains('too large') || reason == 'too_large') return FileProblem.tooLarge;
  if (reason.contains('newer') || reason == 'version') return FileProblem.newer;
  if (reason.contains('checksum') || reason.contains('mismatch')) return FileProblem.checksum;
  if (reason.contains('unsupported') || reason.contains('not a valid') || reason == 'not_bundle') {
    return FileProblem.unsupported;
  }
  return FileProblem.damaged;
}

/// Arabic (or English) message for [e]; unknown errors keep the old
/// "operation failed" text.
String friendlyError(AppLocalizations l, Object e) => switch (fileProblemOf(e)) {
  FileProblem.tooLarge => l.fileErrTooLarge,
  FileProblem.damaged => l.fileErrDamaged,
  FileProblem.unsupported => l.fileErrUnsupported,
  FileProblem.noData => l.fileErrNoData,
  FileProblem.tooManyColumns => l.fileErrTooManyColumns,
  FileProblem.newer => l.fileErrNewer,
  FileProblem.checksum => l.fileErrChecksum,
  null => l.operationFailed('$e'),
};
