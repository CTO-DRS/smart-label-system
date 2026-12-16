import 'dart:io';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:path/path.dart' as p;
import 'package:sls_import/sls_import.dart';

import '../../../app/providers.dart';
import '../../../data/backup/file_store.dart';
import '../../../data/repositories/data_source_repository.dart';

/// Imports CSV/XLSX/JSON bytes or pasted text into a stored data source.
class DataImportService {
  DataImportService(this._repo, this._files);
  final DataSourceRepository _repo;
  final FileStore? _files;

  static const folder = 'imports';
  static const extensions = ['.xlsx', '.xls', '.csv', '.tsv', '.txt', '.json'];

  /// Parses by file extension (content sniffing for unknown ones).
  static ImportResult parse(String fileName, List<int> bytes) {
    final ext = p.extension(fileName).toLowerCase();
    final isZip = bytes.length > 4 && bytes[0] == 0x50 && bytes[1] == 0x4B;
    if (XlsImporter.sniff(bytes)) return XlsImporter().importSync(bytes);
    if (ext == '.xls') throw ImportException('xls.not_ole2');
    if (ext == '.xlsx' || isZip) return XlsxImporter().importSync(bytes);
    if (ext == '.json') return JsonImporter().importSync(bytes);
    return CsvImporter().importSync(bytes);
  }

  /// A table pasted from Excel arrives tab-separated; CSV text also works.
  static ImportResult parseText(String text) =>
      CsvImporter().importText(text.trim(), encoding: 'clipboard');

  Future<String> importBytes(String fileName, List<int> bytes, {String? name}) =>
      _repo.save(name ?? p.basenameWithoutExtension(fileName), parse(fileName, bytes));

  Future<String> importText(String text, String name) => _repo.save(name, parseText(text));

  String? get folderPath => _files?.dir(folder).path;

  /// Files waiting in `<Documents>/SmartLabel/imports`.
  Future<List<File>> candidates() async {
    final f = _files;
    if (f == null) return const [];
    final out = <File>[];
    for (final e in extensions) {
      out.addAll(await f.list(folder, e));
    }
    return out;
  }
}

final dataSourceRepositoryProvider = Provider<DataSourceRepository>(
  (ref) => DataSourceRepository(ref.watch(databaseProvider), ref.watch(auditRepositoryProvider)),
);

final dataImportServiceProvider = Provider<DataImportService>(
  (ref) => DataImportService(ref.watch(dataSourceRepositoryProvider), ref.watch(fileStoreProvider)),
);

final dataSourcesProvider = StreamProvider<List<DataSourceSummary>>(
  (ref) => ref.watch(dataSourceRepositoryProvider).watchAll(),
);

final dataRowsProvider = FutureProvider.family<List<ImportedRow>, String>(
  (ref, id) => ref.watch(dataSourceRepositoryProvider).records(id),
);
