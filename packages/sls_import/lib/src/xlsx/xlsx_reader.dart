import 'dart:convert';

import 'package:archive/archive.dart';
import 'package:xml/xml_events.dart';

import '../import_contracts.dart';
import 'xlsx_dates.dart';

/// A worksheet as rows of cell text (gaps filled with `''`).
typedef XlsxSheet = ({String name, List<List<String>> rows});

/// Minimal, pure-Dart reader for Office Open XML workbooks (`.xlsx`):
/// shared/inline strings (rich text runs joined, phonetic runs skipped),
/// numbers, booleans, errors and dates detected from the cell style.
/// Formulas are read as their cached value. No macros, no `.xls`.
class XlsxReader {
  XlsxReader(List<int> bytes, {this.limits = const ImportLimits()}) {
    if (bytes.length > limits.maxBytes) throw ImportException('file.too_large');
    try {
      _zip = ZipDecoder().decodeBytes(bytes);
    } on Object catch (e) {
      throw ImportException('xlsx.not_zip', '$e');
    }
    final wb = _text('xl/workbook.xml');
    if (wb == null) throw ImportException('xlsx.no_workbook');
    final rels = _relationships(_text('xl/_rels/workbook.xml.rels') ?? '');
    for (final e in parseEvents(wb).whereType<XmlStartElementEvent>()) {
      if (e.localName == 'workbookPr') {
        final v = _attr(e, 'date1904');
        _date1904 = v == '1' || v == 'true';
      } else if (e.localName == 'sheet') {
        final target = rels[_attr(e, 'id')];
        if (target != null) _sheets[_attr(e, 'name') ?? 'Sheet'] = _resolve(target);
      }
    }
    if (_sheets.isEmpty) throw ImportException('xlsx.no_sheets');
    _shared = _sharedStrings(_text('xl/sharedStrings.xml'));
    _dateStyles = _styles(_text('xl/styles.xml'));
  }

  final ImportLimits limits;
  late final Archive _zip;
  final Map<String, String> _sheets = {};
  bool _date1904 = false;
  List<String> _shared = const [];
  Set<int> _dateStyles = const {};

  List<String> get sheetNames => _sheets.keys.toList();

  /// Reads [name] (default: the first sheet).
  XlsxSheet sheet([String? name]) {
    final sheetName = name ?? sheetNames.first;
    final path = _sheets[sheetName];
    if (path == null) throw ImportException('xlsx.sheet_missing', sheetName);
    final xml = _text(path) ?? (throw ImportException('xlsx.sheet_missing', path));
    final rows = <int, List<String>>{};
    List<String>? row;
    int? col;
    String? type;
    int? style;
    var nextRow = 0, nextCol = 0;
    final val = StringBuffer();
    var inValue = false, inPhonetic = false;
    for (final e in parseEvents(xml)) {
      if (e is XmlStartElementEvent) {
        switch (e.localName) {
          case 'row':
            final r = int.tryParse(_attr(e, 'r') ?? '');
            nextRow = r ?? nextRow + 1;
            if (nextRow > limits.maxRows + 1) return (name: sheetName, rows: _dense(rows));
            row = rows[nextRow - 1] = <String>[];
            nextCol = 0;
            if (e.isSelfClosing) row = null;
          case 'c':
            final ref = _attr(e, 'r');
            col = ref == null ? nextCol : _colIndex(ref);
            if (col >= limits.maxColumns) throw ImportException('columns.too_many', '${col + 1}');
            nextCol = col + 1;
            type = _attr(e, 't');
            style = int.tryParse(_attr(e, 's') ?? '');
            val.clear();
            if (e.isSelfClosing) col = null;
          case 'v' || 't':
            inValue = !inPhonetic && !e.isSelfClosing;
          case 'rPh':
            inPhonetic = !e.isSelfClosing;
        }
      } else if (e is XmlTextEvent || e is XmlCDATAEvent) {
        if (inValue && col != null) {
          val.write(e is XmlTextEvent ? e.value : (e as XmlCDATAEvent).value);
        }
      } else if (e is XmlEndElementEvent) {
        switch (e.localName) {
          case 'v' || 't':
            inValue = false;
          case 'rPh':
            inPhonetic = false;
          case 'c':
            if (row != null && col != null) {
              while (row.length < col) {
                row.add('');
              }
              row.add(_cellText(val.toString(), type, style));
            }
            col = null;
          case 'row':
            row = null;
        }
      }
    }
    return (name: sheetName, rows: _dense(rows));
  }

  String _cellText(String v, String? t, int? s) {
    final text = switch (t) {
      's' => () {
        final i = int.tryParse(v.trim());
        return i != null && i >= 0 && i < _shared.length ? _shared[i] : '';
      }(),
      'b' => v.trim() == '1' ? 'TRUE' : 'FALSE',
      'str' || 'inlineStr' || 'e' => v,
      _ when v.trim().isEmpty => '',
      _ when s != null && _dateStyles.contains(s) => () {
        final d = double.tryParse(v.trim());
        return d == null ? v : excelSerialToIso(d, date1904: _date1904);
      }(),
      _ => excelNumberText(v),
    };
    return text.length > limits.maxCellChars ? text.substring(0, limits.maxCellChars) : text;
  }

  static List<List<String>> _dense(Map<int, List<String>> rows) {
    if (rows.isEmpty) return [];
    final last = rows.keys.reduce((a, b) => a > b ? a : b);
    return [for (var i = 0; i <= last; i++) rows[i] ?? <String>[]];
  }

  String? _text(String path) {
    final f = _zip.findFile(path);
    if (f == null || !f.isFile) return null;
    if (f.size > limits.maxBytes) throw ImportException('xlsx.part_too_large', path);
    final b = f.readBytes();
    if (b == null) return null;
    if (b.length > limits.maxBytes) throw ImportException('xlsx.part_too_large', path);
    return utf8.decode(b, allowMalformed: true);
  }

  static String? _attr(XmlStartElementEvent e, String local) {
    for (final a in e.attributes) {
      if (a.localName == local) return a.value;
    }
    return null;
  }

  static Map<String, String> _relationships(String xml) => {
    for (final e in parseEvents(xml).whereType<XmlStartElementEvent>())
      if (e.localName == 'Relationship' && _attr(e, 'Id') != null && _attr(e, 'Target') != null)
        _attr(e, 'Id')!: _attr(e, 'Target')!,
  };

  static String _resolve(String target) =>
      target.startsWith('/') ? target.substring(1) : 'xl/${target.replaceFirst('./', '')}';

  static List<String> _sharedStrings(String? xml) {
    if (xml == null) return const [];
    final out = <String>[];
    final b = StringBuffer();
    var inT = false, inPh = false;
    for (final e in parseEvents(xml)) {
      if (e is XmlStartElementEvent) {
        if (e.localName == 'si') b.clear();
        if (e.localName == 'rPh') inPh = !e.isSelfClosing;
        if (e.localName == 't') inT = !inPh && !e.isSelfClosing;
        if (e.localName == 'si' && e.isSelfClosing) out.add('');
      } else if (e is XmlTextEvent && inT) {
        b.write(e.value);
      } else if (e is XmlEndElementEvent) {
        if (e.localName == 't') inT = false;
        if (e.localName == 'rPh') inPh = false;
        if (e.localName == 'si') out.add(b.toString());
      }
    }
    return out;
  }

  static Set<int> _styles(String? xml) {
    if (xml == null) return const {};
    final customDate = <int>{};
    final out = <int>{};
    var inXfs = false, xf = 0;
    for (final e in parseEvents(xml)) {
      if (e is XmlStartElementEvent) {
        if (e.localName == 'numFmt') {
          final id = int.tryParse(_attr(e, 'numFmtId') ?? '');
          if (id != null && isDateFormatCode(_attr(e, 'formatCode') ?? '')) customDate.add(id);
        } else if (e.localName == 'cellXfs') {
          inXfs = !e.isSelfClosing;
        } else if (e.localName == 'xf' && inXfs) {
          final id = int.tryParse(_attr(e, 'numFmtId') ?? '0') ?? 0;
          if (builtinDateFormats.contains(id) || customDate.contains(id)) out.add(xf);
          xf++;
        }
      } else if (e is XmlEndElementEvent && e.localName == 'cellXfs') {
        inXfs = false;
      }
    }
    return out;
  }
}

/// `"BC12"` → 54 (0-based column of an A1 reference).
int _colIndex(String ref) {
  var n = 0;
  for (final c in ref.toUpperCase().codeUnits) {
    if (c < 65 || c > 90) break;
    n = n * 26 + (c - 64);
  }
  return n - 1;
}
