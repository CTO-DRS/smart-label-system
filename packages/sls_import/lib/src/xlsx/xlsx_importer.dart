import '../import_contracts.dart';
import '../table_result.dart';
import 'xlsx_reader.dart';

/// XLSX → [ImportResult] from one sheet (default: the first). The first
/// non-empty row is the header when [hasHeader].
class XlsxImporter implements DataImporter {
  XlsxImporter({this.sheet, this.hasHeader = true, this.limits = const ImportLimits()});

  final String? sheet;
  final bool hasHeader;
  final ImportLimits limits;

  @override
  ImportFormat get format => ImportFormat.xlsx;

  @override
  Future<ImportResult> import(List<int> bytes) async => importSync(bytes);

  static List<String> sheetNamesOf(List<int> bytes) => XlsxReader(bytes).sheetNames;

  ImportResult importSync(List<int> bytes) {
    final s = XlsxReader(bytes, limits: limits).sheet(sheet);
    return tableToResult(s.name, s.rows, ImportFormat.xlsx, hasHeader: hasHeader, limits: limits);
  }
}
