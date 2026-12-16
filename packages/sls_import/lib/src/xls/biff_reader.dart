import 'dart:math' as math;
import 'dart:typed_data';

import '../import_contracts.dart';
import '../xlsx/xlsx_dates.dart';
import 'cfb_reader.dart';

/// A worksheet as rows of cell text (gaps filled with `''`).
typedef XlsSheet = ({String name, List<List<String>> rows});

/// Pure-Dart reader for legacy Excel 97–2003 workbooks (`.xls`, BIFF8 in an
/// OLE2 container): shared strings (split across CONTINUE records), inline
/// labels, numbers, RK/MULRK, booleans, errors, cached formula results and
/// dates detected from the cell format. BIFF5 (Excel 95) and password
/// protected files are rejected with a clear code.
class XlsReader {
  XlsReader(List<int> bytes, {this.limits = const ImportLimits()}) {
    if (bytes.length > limits.maxBytes) throw ImportException('file.too_large');
    final cfb = CfbReader(bytes);
    _wb = cfb.stream('Workbook', maxBytes: limits.maxBytes) ??
        (cfb.stream('Book') != null
            ? throw ImportException('xls.biff5_unsupported')
            : throw ImportException('xls.no_workbook'));
    _readGlobals();
  }

  final ImportLimits limits;
  late final Uint8List _wb;
  final List<({String name, int pos})> _sheets = [];
  final List<String> _sst = [];
  final Map<int, String> _formats = {};
  final List<int> _xfFormat = [];
  bool _date1904 = false;

  List<String> get sheetNames => [for (final s in _sheets) s.name];

  Iterable<({int type, Uint8List data})> _records(int from) sync* {
    final d = ByteData.sublistView(_wb);
    var pos = from;
    while (pos + 4 <= _wb.length) {
      final type = d.getUint16(pos, Endian.little);
      final len = d.getUint16(pos + 2, Endian.little);
      if (pos + 4 + len > _wb.length) throw ImportException('xls.corrupt', 'record at $pos');
      yield (type: type, data: Uint8List.sublistView(_wb, pos + 4, pos + 4 + len));
      pos += 4 + len;
    }
  }

  static int _u16(Uint8List b, int o) => b[o] | (b[o + 1] << 8);

  void _readGlobals() {
    var first = true;
    List<Uint8List>? sst;
    for (final r in _records(0)) {
      if (first) {
        if (r.type != 0x0809 || r.data.length < 2) throw ImportException('xls.not_biff8');
        if (_u16(r.data, 0) != 0x0600) throw ImportException('xls.biff5_unsupported');
        first = false;
        continue;
      }
      if (r.type == 0x003C && sst != null) {
        sst.add(r.data);
        continue;
      }
      if (sst != null) {
        _readSst(sst);
        sst = null;
      }
      switch (r.type) {
        case 0x002F:
          throw ImportException('xls.encrypted');
        case 0x0022:
          _date1904 = r.data.length >= 2 && _u16(r.data, 0) == 1;
        case 0x0085:
          if (r.data.length >= 8 && r.data[5] == 0) {
            final pos = ByteData.sublistView(r.data).getUint32(0, Endian.little);
            final name = biffChars(r.data, 8, r.data[6], r.data[7] & 1 == 1);
            _sheets.add((name: name, pos: pos));
          }
        case 0x00FC:
          sst = [r.data];
        case 0x041E:
          if (r.data.length >= 5) {
            final n = _u16(r.data, 2);
            final wide = r.data[4] & 1 == 1;
            if (5 + n * (wide ? 2 : 1) <= r.data.length) {
              _formats[_u16(r.data, 0)] = biffChars(r.data, 5, n, wide);
            }
          }
        case 0x00E0:
          if (r.data.length >= 4) _xfFormat.add(_u16(r.data, 2));
        case 0x000A:
          if (_sheets.isEmpty) throw ImportException('xls.no_sheets');
          return;
      }
    }
    throw ImportException('xls.corrupt', 'no globals EOF');
  }

  void _readSst(List<Uint8List> segments) {
    final r = _SegmentReader(segments);
    final unique = ByteData.sublistView(segments.first).getUint32(4, Endian.little);
    r.skip(8);
    for (var i = 0; i < unique && !r.done; i++) {
      final cch = r.u16();
      final flags = r.u8();
      final runs = flags & 8 != 0 ? r.u16() : 0;
      final ext = flags & 4 != 0 ? r.u32() : 0;
      _sst.add(_clip(r.chars(cch, flags & 1 == 1)));
      r.skip(runs * 4 + ext);
    }
  }

  String _clip(String s) => s.length > limits.maxCellChars ? s.substring(0, limits.maxCellChars) : s;

  bool _isDate(int xf) {
    if (xf < 0 || xf >= _xfFormat.length) return false;
    final f = _xfFormat[xf];
    if (builtinDateFormats.contains(f)) return true;
    final code = _formats[f];
    return code != null && isDateFormatCode(code);
  }

  String _number(double v, int xf) {
    if (v.isNaN || v.isInfinite) return '';
    if (_isDate(xf) && v >= 0) return excelSerialToIso(v, date1904: _date1904);
    return excelNumberText(v.toString());
  }

  static double _rk(int rk) {
    final double v;
    if (rk & 2 != 0) {
      v = (rk >> 2).toSigned(30).toDouble();
    } else {
      final b = ByteData(8)..setUint32(4, rk & 0xFFFFFFFC, Endian.little);
      v = b.getFloat64(0, Endian.little);
    }
    return rk & 1 != 0 ? v / 100 : v;
  }

  static String _xlString(Uint8List b, int o) {
    if (o + 3 > b.length) return '';
    final n = _u16(b, o);
    final wide = b[o + 2] & 1 == 1;
    final avail = (b.length - o - 3) ~/ (wide ? 2 : 1);
    return biffChars(b, o + 3, math.min(n, avail), wide);
  }

  /// Reads [name] (default: the first sheet).
  XlsSheet sheet([String? name]) {
    final s = name == null
        ? _sheets.first
        : _sheets.where((e) => e.name == name).firstOrNull ??
              (throw ImportException('xls.sheet_missing', name));
    final cells = <int, Map<int, String>>{};
    int? formulaRow, formulaCol;
    void put(int row, int col, String text) {
      if (row > limits.maxRows + 1) return;
      if (col >= limits.maxColumns) throw ImportException('columns.too_many', '${col + 1}');
      (cells[row] ??= {})[col] = _clip(text);
    }

    var first = true;
    for (final r in _records(s.pos)) {
      final b = r.data;
      if (first) {
        if (r.type != 0x0809) throw ImportException('xls.corrupt', 'sheet BOF');
        first = false;
        continue;
      }
      if (r.type == 0x000A) break;
      if (b.length < 6 && r.type != 0x0207) continue;
      final d = ByteData.sublistView(b);
      switch (r.type) {
        case 0x00FD when b.length >= 10:
          final i = d.getUint32(6, Endian.little);
          put(_u16(b, 0), _u16(b, 2), i < _sst.length ? _sst[i] : '');
        case 0x0203 when b.length >= 14:
          put(_u16(b, 0), _u16(b, 2), _number(d.getFloat64(6, Endian.little), _u16(b, 4)));
        case 0x027E when b.length >= 10:
          put(_u16(b, 0), _u16(b, 2), _number(_rk(d.getUint32(6, Endian.little)), _u16(b, 4)));
        case 0x00BD:
          final row = _u16(b, 0);
          var col = _u16(b, 2);
          for (var o = 4; o + 6 <= b.length - 2; o += 6, col++) {
            put(row, col, _number(_rk(d.getUint32(o + 2, Endian.little)), _u16(b, o)));
          }
        case 0x0204 || 0x00D6:
          put(_u16(b, 0), _u16(b, 2), _xlString(b, 6));
        case 0x0205 when b.length >= 8:
          put(_u16(b, 0), _u16(b, 2), b[7] == 1 ? '#ERR' : (b[6] == 1 ? 'TRUE' : 'FALSE'));
        case 0x0006 when b.length >= 14:
          final row = _u16(b, 0), col = _u16(b, 2);
          if (_u16(b, 12) == 0xFFFF) {
            switch (b[6]) {
              case 0:
                formulaRow = row;
                formulaCol = col;
              case 1:
                put(row, col, b[8] == 1 ? 'TRUE' : 'FALSE');
              case 2:
                put(row, col, '#ERR');
            }
          } else {
            put(row, col, _number(d.getFloat64(6, Endian.little), _u16(b, 4)));
          }
        case 0x0207:
          if (formulaRow != null) put(formulaRow, formulaCol!, _xlString(b, 0));
          formulaRow = formulaCol = null;
      }
    }
    if (cells.isEmpty) return (name: s.name, rows: const []);
    final lastRow = cells.keys.reduce(math.max);
    final rows = <List<String>>[];
    for (var i = 0; i <= lastRow; i++) {
      final m = cells[i];
      if (m == null || m.isEmpty) {
        rows.add(<String>[]);
        continue;
      }
      final lastCol = m.keys.reduce(math.max);
      rows.add([for (var c = 0; c <= lastCol; c++) m[c] ?? '']);
    }
    return (name: s.name, rows: rows);
  }
}

/// Reads SST data across CONTINUE records: a string's characters may break
/// into the next record, which then starts with a fresh option byte.
class _SegmentReader {
  _SegmentReader(this._segs);
  final List<Uint8List> _segs;
  int _seg = 0, _pos = 0;

  bool get done => _seg >= _segs.length - 1 && _pos >= _segs[_seg].length;

  void _advance() {
    if (_seg + 1 >= _segs.length) throw ImportException('xls.corrupt', 'sst overrun');
    _seg++;
    _pos = 0;
  }

  int u8() {
    while (_pos >= _segs[_seg].length) {
      _advance();
    }
    return _segs[_seg][_pos++];
  }

  int u16() => u8() | (u8() << 8);
  int u32() => u16() | (u16() << 16);

  void skip(int n) {
    while (n > 0) {
      if (_pos >= _segs[_seg].length) _advance();
      final take = math.min(n, _segs[_seg].length - _pos);
      _pos += take;
      n -= take;
    }
  }

  String chars(int count, bool wide) {
    final out = StringBuffer();
    var left = count;
    while (left > 0) {
      if (_pos >= _segs[_seg].length) {
        _advance();
        wide = _segs[_seg][_pos++] & 1 == 1;
      }
      final seg = _segs[_seg];
      final take = math.min(left, (seg.length - _pos) ~/ (wide ? 2 : 1));
      if (take == 0) throw ImportException('xls.corrupt', 'split character');
      out.write(biffChars(seg, _pos, take, wide));
      _pos += take * (wide ? 2 : 1);
      left -= take;
    }
    return out.toString();
  }
}
