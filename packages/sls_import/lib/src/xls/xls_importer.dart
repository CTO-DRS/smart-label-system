import '../import_contracts.dart';
import '../table_result.dart';
import 'biff_reader.dart';
import 'cfb_reader.dart';

/// Legacy Excel 97–2003 `.xls` → [ImportResult] from one sheet (default: the
/// first). Same row/header rules as the XLSX importer.
class XlsImporter implements DataImporter {
  XlsImporter({this.sheet, this.hasHeader = true, this.limits = const ImportLimits()});

  final String? sheet;
  final bool hasHeader;
  final ImportLimits limits;

  /// Whether [bytes] look like an OLE2 container (legacy Office file).
  static bool sniff(List<int> bytes) => CfbReader.isCfb(bytes);

  static List<String> sheetNamesOf(List<int> bytes) => _guard(() => XlsReader(bytes).sheetNames);

  /// Damaged files surface as [ImportException] (`xls.corrupt`), never as a
  /// raw range error.
  static T _guard<T>(T Function() f) {
    try {
      return f();
    } on ImportException {
      rethrow;
    } on Object catch (e) {
      if (e is RangeError || e is ArgumentError || e is FormatException || e is StateError) {
        throw ImportException('xls.corrupt', '$e');
      }
      rethrow;
    }
  }

  @override
  ImportFormat get format => ImportFormat.xls;

  @override
  Future<ImportResult> import(List<int> bytes) async => importSync(bytes);

  ImportResult importSync(List<int> bytes) {
    final s = _guard(() => XlsReader(bytes, limits: limits).sheet(sheet));
    return tableToResult(s.name, s.rows, ImportFormat.xls, hasHeader: hasHeader, limits: limits);
  }
}
