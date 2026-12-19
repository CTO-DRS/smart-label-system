import '../import_contracts.dart';
import '../mapping/synonyms.dart';
import 'product_record.dart';

/// Columns of the library's CSV export (also read back on import).
const productCsvColumns = [
  'name',
  'sku',
  'barcode',
  'price',
  'currency',
  'unit',
  'expiry_days',
  'notes',
];

const _extra = <String, List<String>>{
  'expiry_days': ['expiry_days', 'shelf_life', 'صلاحيه_ايام', 'ايام_صلاحيه', 'مده_صلاحيه'],
  'notes': ['notes', 'note', 'ملاحظات', 'ملاحظه'],
};

String? _group(String column) {
  final k = normalizeKey(column);
  for (final e in _extra.entries) {
    if (e.value.map(normalizeKey).contains(k)) return e.key;
  }
  return synonymGroupOf(column);
}

/// Products read from an imported table, and the rows that could not be
/// used (row number → error codes).
class ProductImport {
  const ProductImport(this.products, this.rejected);
  final List<ProductRecord> products;
  final Map<int, List<String>> rejected;
}

/// Maps an imported CSV/XLSX/JSON table onto products by its headers
/// (Arabic or English, see `fieldSynonyms`). A row needs at least a name.
ProductImport productsFromImport(ImportResult r, {String defaultCurrency = 'SAR'}) {
  final col = <String, String>{};
  for (final c in r.columns) {
    final g = _group(c);
    if (g != null) col.putIfAbsent(g == 'name_ar' ? 'name' : g, () => c);
  }
  String? v(ImportedRow row, String key) {
    final c = col[key];
    final s = c == null ? null : unescapeCsvFormula('${row.values[c] ?? ''}'.trim());
    return s == null || s.isEmpty ? null : s;
  }

  final out = <ProductRecord>[];
  final bad = <int, List<String>>{};
  for (final row in r.rows) {
    final priceText = v(row, 'price');
    final price = priceText == null ? 0 : parsePriceMinor(priceText);
    final exp = v(row, 'expiry_days') ?? v(row, 'expiry');
    final p = ProductRecord(
      name: v(row, 'name') ?? v(row, 'name_en') ?? '',
      sku: v(row, 'sku') ?? '',
      barcode: v(row, 'barcode') == null ? null : latinDigits(v(row, 'barcode')!),
      priceMinor: price ?? -1,
      currency: (v(row, 'currency') ?? defaultCurrency).toUpperCase(),
      unit: v(row, 'unit'),
      expiryDays: exp == null ? null : int.tryParse(latinDigits(exp)),
      notes: v(row, 'notes'),
    );
    final errors = p.validate();
    if (errors.isEmpty) {
      out.add(p);
    } else {
      bad[row.rowNo] = [for (final e in errors.entries) '${e.key}.${e.value}'];
    }
  }
  return ProductImport(out, bad);
}

/// Cell starts a spreadsheet would run as a formula (OWASP CSV injection).
const _formulaStarts = '=+-@\t\r';

/// Undoes [productsToCsv]'s `'` guard on import (`'=1+1` → `=1+1`).
String unescapeCsvFormula(String s) =>
    s.length > 1 && s[0] == "'" && _formulaStarts.contains(s[1]) ? s.substring(1) : s;

/// RFC 4180 CSV (UTF-8 with BOM so Excel shows Arabic), CRLF line ends.
/// Cells starting with `=`, `+`, `-`, `@`, tab or CR get a leading `'` so a
/// spreadsheet shows them as text instead of running them.
String productsToCsv(Iterable<ProductRecord> products) {
  String q(Object? v) {
    var s = v?.toString() ?? '';
    if (s.isNotEmpty && _formulaStarts.contains(s[0])) s = "'$s";
    return RegExp(r'[",\r\n]').hasMatch(s) ? '"${s.replaceAll('"', '""')}"' : s;
  }

  final b = StringBuffer('\uFEFF')..write(productCsvColumns.join(','));
  for (final p in products) {
    b
      ..write('\r\n')
      ..write(
        [
          p.name,
          p.sku,
          p.barcode,
          p.priceText,
          p.currency,
          p.unit,
          p.expiryDays,
          p.notes,
        ].map(q).join(','),
      );
  }
  b.write('\r\n');
  return b.toString();
}
