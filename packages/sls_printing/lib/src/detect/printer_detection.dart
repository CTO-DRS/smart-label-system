import 'package:meta/meta.dart';

import '../model/printer_profile.dart';

/// How sure a suggestion is, for the UI.
enum ConfidenceLevel { high, medium, low }

/// A suggested command language for a found printer.
@immutable
class PrinterSuggestion {
  const PrinterSuggestion({
    required this.language,
    required this.confidence,
    required this.vendor,
    required this.source,
    this.pattern,
    this.note,
    this.noteAr,
  });

  final PrinterLanguage language;

  /// 0–1. Table values are judgement, not measurements; see the table notes.
  final double confidence;
  final String vendor;

  /// `driver` (Windows driver name), `name` (queue name), `usb` (vendor
  /// id), `usb_product` (vendor id + product name) or `fallback`.
  final String source;

  /// The table entry that matched (glob or hex vendor id).
  final String? pattern;

  /// Why, in English and Arabic (from the table).
  final String? note, noteAr;

  /// [noteAr] for Arabic, else [note].
  String? noteFor(String languageCode) => languageCode == 'ar' ? (noteAr ?? note) : note;

  ConfidenceLevel get level => confidence >= 0.8
      ? ConfidenceLevel.high
      : (confidence >= 0.5 ? ConfidenceLevel.medium : ConfidenceLevel.low);

  @override
  String toString() => '${language.name}@${confidence.toStringAsFixed(2)}($source:$pattern)';
}

@immutable
class _Rule {
  const _Rule(this.pattern, this.vendor, this.language, this.confidence, this.note, this.noteAr);
  final String pattern, vendor;
  final PrinterLanguage language;
  final double confidence;
  final String? note, noteAr;

  static _Rule parse(Map<String, Object?> j, {String? vendor}) {
    final conf = (j['confidence']! as num).toDouble();
    if (conf < 0 || conf > 1) throw FormatException('confidence $conf');
    return _Rule(
      j['pattern']! as String,
      (j['vendor'] as String?) ?? vendor ?? '',
      PrinterLanguage.values.byName(j['language']! as String),
      conf,
      j['note'] as String?,
      j['noteAr'] as String?,
    );
  }
}

@immutable
class _UsbVendor {
  const _UsbVendor(this.vid, this.rule, this.products);
  final int vid;
  final _Rule rule;
  final List<_Rule> products;
}

/// The detection table (an app asset, `assets/printing/detection.json`):
/// Windows driver-name globs and USB vendor ids → suggested language with a
/// confidence. Rules are tried in file order, so specific patterns come
/// first. Pure Dart; the caller loads and decodes the JSON.
class DetectionTable {
  DetectionTable._(this._driverRules, this._usb, this._fallback);

  factory DetectionTable.fromJson(Map<String, Object?> j) {
    final rules = [
      for (final r in (j['driverRules']! as List).cast<Map<String, Object?>>()) _Rule.parse(r),
    ];
    final usb = <int, _UsbVendor>{};
    for (final v in (j['usbVendors']! as List).cast<Map<String, Object?>>()) {
      final vid = int.parse(v['vid']! as String, radix: 16);
      if (usb.containsKey(vid)) throw FormatException('duplicate vid ${v['vid']}');
      final vendor = v['vendor']! as String;
      usb[vid] = _UsbVendor(vid, _Rule.parse({...v, 'pattern': v['vid']}), [
        for (final p in ((v['productRules'] as List?) ?? const []).cast<Map<String, Object?>>())
          _Rule.parse(p, vendor: vendor),
      ]);
    }
    final f = (j['fallback']! as Map).cast<String, Object?>();
    return DetectionTable._(rules, usb, _Rule.parse({...f, 'pattern': '*'}));
  }

  final List<_Rule> _driverRules;
  final Map<int, _UsbVendor> _usb;
  final _Rule _fallback;

  /// USB vendor ids the table knows.
  Set<int> get knownVendorIds => _usb.keys.toSet();

  /// Suggestion for an installed Windows printer: the driver name is tried
  /// first (it names the hardware), then the queue name the user may have
  /// renamed. Falls back to the system driver.
  PrinterSuggestion forWindowsPrinter({required String queueName, String? driverName}) {
    if (driverName != null) {
      final r = _firstMatch(driverName);
      if (r != null) return _suggest(r, 'driver');
    }
    final r = _firstMatch(queueName);
    if (r != null) return _suggest(r, 'name', scale: 0.9);
    return _suggest(_fallback, 'fallback');
  }

  /// Suggestion for a USB device: product-name rules of the vendor first,
  /// then the vendor default, then the fallback.
  PrinterSuggestion forUsb(int vendorId, {String? productName}) {
    final v = _usb[vendorId];
    if (v == null) {
      final r = productName == null ? null : _firstMatch(productName);
      return r == null ? _suggest(_fallback, 'fallback') : _suggest(r, 'name', scale: 0.8);
    }
    if (productName != null) {
      for (final p in v.products) {
        if (globMatch(p.pattern, productName)) return _suggest(p, 'usb_product');
      }
    }
    return _suggest(v.rule, 'usb');
  }

  /// A printer reached only by address (manual IP): nothing to match.
  PrinterSuggestion forNetwork() => _suggest(_fallback, 'fallback');

  _Rule? _firstMatch(String s) {
    for (final r in _driverRules) {
      if (globMatch(r.pattern, s)) return r;
    }
    return null;
  }

  static PrinterSuggestion _suggest(_Rule r, String source, {double scale = 1}) =>
      PrinterSuggestion(
        language: r.language,
        confidence: double.parse((r.confidence * scale).toStringAsFixed(2)),
        vendor: r.vendor,
        source: source,
        pattern: r.pattern,
        note: r.note,
        noteAr: r.noteAr,
      );
}

/// Case-insensitive whole-string glob: `*` any run, `?` one character.
bool globMatch(String pattern, String input) {
  final p = pattern.toLowerCase(), s = input.trim().toLowerCase();
  var pi = 0, si = 0, star = -1, mark = 0;
  while (si < s.length) {
    if (pi < p.length && (p[pi] == '?' || p[pi] == s[si])) {
      pi++;
      si++;
    } else if (pi < p.length && p[pi] == '*') {
      star = pi++;
      mark = si;
    } else if (star >= 0) {
      pi = star + 1;
      si = ++mark;
    } else {
      return false;
    }
  }
  while (pi < p.length && p[pi] == '*') {
    pi++;
  }
  return pi == p.length;
}
