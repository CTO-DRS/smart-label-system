import 'dart:convert';
import 'dart:typed_data';

import '../import_contracts.dart';

/// Minimal reader for the Compound File Binary format ([MS-CFB]) that wraps
/// legacy `.xls` workbooks: finds a stream by name and returns its bytes.
/// Every chain walk is bounded, so a corrupt or hostile file cannot loop.
class CfbReader {
  CfbReader(List<int> bytes) : _b = bytes is Uint8List ? bytes : Uint8List.fromList(bytes) {
    if (!isCfb(_b)) throw ImportException('xls.not_ole2');
    _d = ByteData.sublistView(_b);
    final shift = _d.getUint16(0x1E, Endian.little);
    if (shift != 9 && shift != 12) throw ImportException('xls.corrupt', 'sector shift $shift');
    _sector = 1 << shift;
    _miniSector = 1 << _d.getUint16(0x20, Endian.little);
    _miniCutoff = _d.getUint32(0x38, Endian.little);
    _readFat();
    _readDirectory();
  }

  static const _signature = [0xD0, 0xCF, 0x11, 0xE0, 0xA1, 0xB1, 0x1A, 0xE1];
  static const _endOfChain = 0xFFFFFFFE;

  /// Whether [bytes] start with the OLE2 / CFB signature.
  static bool isCfb(List<int> bytes) {
    if (bytes.length < 512) return false;
    for (var i = 0; i < 8; i++) {
      if (bytes[i] != _signature[i]) return false;
    }
    return true;
  }

  final Uint8List _b;
  late final ByteData _d;
  late final int _sector;
  late final int _miniSector;
  late final int _miniCutoff;
  final List<int> _fat = [];
  final List<({String name, int type, int start, int size})> _entries = [];

  int get _sectorCount => (_b.length - _sector) ~/ _sector + 1;

  int _offset(int sector) => (sector + 1) * _sector;

  int _u32(int off) {
    if (off < 0 || off + 4 > _b.length) throw ImportException('xls.corrupt', 'offset $off');
    return _d.getUint32(off, Endian.little);
  }

  void _readFat() {
    final fatSectors = <int>[];
    for (var i = 0; i < 109; i++) {
      final s = _u32(0x4C + i * 4);
      if (s >= 0xFFFFFFFA) break;
      fatSectors.add(s);
    }
    var difat = _u32(0x44);
    final perSector = _sector ~/ 4;
    for (var guard = 0; difat < 0xFFFFFFFA; guard++) {
      if (guard > _sectorCount) throw ImportException('xls.corrupt', 'difat loop');
      for (var i = 0; i < perSector - 1; i++) {
        final s = _u32(_offset(difat) + i * 4);
        if (s < 0xFFFFFFFA) fatSectors.add(s);
      }
      difat = _u32(_offset(difat) + (perSector - 1) * 4);
    }
    for (final s in fatSectors) {
      for (var i = 0; i < perSector; i++) {
        _fat.add(_u32(_offset(s) + i * 4));
      }
    }
  }

  List<int> _chain(int start, List<int> table) {
    final out = <int>[];
    var s = start;
    while (s != _endOfChain && s < 0xFFFFFFFA) {
      if (s >= table.length || out.length > table.length) {
        throw ImportException('xls.corrupt', 'bad chain');
      }
      out.add(s);
      s = table[s];
    }
    return out;
  }

  Uint8List _readChain(int start, int size) {
    final out = BytesBuilder(copy: false);
    for (final s in _chain(start, _fat)) {
      final off = _offset(s);
      if (off + _sector > _b.length) {
        out.add(Uint8List.sublistView(_b, off.clamp(0, _b.length)));
        break;
      }
      out.add(Uint8List.sublistView(_b, off, off + _sector));
    }
    final all = out.takeBytes();
    if (size > all.length) throw ImportException('xls.corrupt', 'short stream');
    return Uint8List.sublistView(all, 0, size);
  }

  void _readDirectory() {
    final dir = _readChain(_u32(0x30), _chain(_u32(0x30), _fat).length * _sector);
    final dd = ByteData.sublistView(dir);
    for (var off = 0; off + 128 <= dir.length; off += 128) {
      final type = dir[off + 66];
      if (type == 0) continue;
      final nameLen = dd.getUint16(off + 64, Endian.little).clamp(2, 64);
      final codes = [
        for (var i = 0; i < nameLen - 2; i += 2) dd.getUint16(off + i, Endian.little),
      ];
      _entries.add((
        name: String.fromCharCodes(codes),
        type: type,
        start: dd.getUint32(off + 116, Endian.little),
        size: dd.getUint32(off + 120, Endian.little),
      ));
    }
    if (_entries.isEmpty || _entries.first.type != 5) throw ImportException('xls.corrupt', 'no root');
  }

  /// Stream names (for diagnostics).
  List<String> get names => [for (final e in _entries) e.name];

  /// Bytes of the stream called [name] (case-insensitive), or `null`.
  Uint8List? stream(String name, {int maxBytes = 1 << 30}) {
    final lower = name.toLowerCase();
    final e = _entries.where((e) => e.type == 2 && e.name.toLowerCase() == lower).firstOrNull;
    if (e == null) return null;
    if (e.size > maxBytes) throw ImportException('file.too_large', '${e.size}');
    if (e.size >= _miniCutoff) return _readChain(e.start, e.size);
    final root = _entries.first;
    final mini = _readChain(root.start, root.size);
    final miniFat = <int>[];
    final mf = _readChain(_u32(0x3C), _chain(_u32(0x3C), _fat).length * _sector);
    final mfd = ByteData.sublistView(mf);
    for (var i = 0; i + 4 <= mf.length; i += 4) {
      miniFat.add(mfd.getUint32(i, Endian.little));
    }
    final out = BytesBuilder(copy: false);
    for (final s in _chain(e.start, miniFat)) {
      final off = s * _miniSector;
      if (off + _miniSector > mini.length) throw ImportException('xls.corrupt', 'mini sector');
      out.add(Uint8List.sublistView(mini, off, off + _miniSector));
    }
    final all = out.takeBytes();
    if (e.size > all.length) throw ImportException('xls.corrupt', 'short mini stream');
    return Uint8List.sublistView(all, 0, e.size);
  }
}

/// Decodes Latin-1 ("compressed") or UTF-16LE BIFF character data.
String biffChars(Uint8List b, int off, int count, bool wide) {
  if (wide) {
    final d = ByteData.sublistView(b, off, off + count * 2);
    return String.fromCharCodes([for (var i = 0; i < count; i++) d.getUint16(i * 2, Endian.little)]);
  }
  return latin1.decode(Uint8List.sublistView(b, off, off + count));
}
