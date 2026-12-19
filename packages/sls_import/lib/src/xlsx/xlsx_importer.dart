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

  static List<String> sheetNamesOf(List<int> bytes) => _guard(() => XlsxReader(bytes).sheetNames);

  /// Damaged XML, zip limits or odd values surface as [ImportException]
  /// (`xlsx.corrupt`) instead of a parser error (found by fuzz tests).
  static T _guard<T>(T Function() f) {
    try {
      return f();
    } on ImportException {
      rethrow;
    } on Error catch (e) {
      if (e is RangeError || e is ArgumentError || e is StateError || e is TypeError) {
        throw ImportException('xlsx.corrupt', '$e');
      }
      rethrow;
    } on Exception catch (e) {
      throw ImportException('xlsx.corrupt', '$e');
    }
  }

  ImportResult importSync(List<int> bytes) {
    final s = _guard(() => XlsxReader(bytes, limits: limits).sheet(sheet));
    return tableToResult(s.name, s.rows, ImportFormat.xlsx, hasHeader: hasHeader, limits: limits);
  }
}
