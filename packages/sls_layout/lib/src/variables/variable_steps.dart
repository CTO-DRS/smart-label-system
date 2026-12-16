import 'package:sls_core/sls_core.dart';

import '../merge/formatters.dart';
import 'dates.dart';
import 'merge_context.dart';

/// Formatter steps added in Phase 3 for variable data. They plug into
/// `FormatPipeline` (see `formatters.dart`), so they work in bindings and in
/// `{{field|step}}` placeholders alike:
///
/// - `pad:N[:C]` — left-pad to N characters with C (default `0`)
/// - `padright:N[:C]` — right-pad
/// - `serial:START[:STEP]` — counter: input n (1-based, e.g. `$seq`) →
///   START + (n-1)×STEP; integers only, BigInt exact
/// - `add:N` — integer addition
/// - `checkdigit` — appends the GS1 mod-10 check digit to a numeric string
/// - `date:PATTERN[:ar|en]` — reformats a date (`yyyy-MM-dd…` or
///   `dd/MM/yyyy` input); tokens `yyyy yy MMMM MM M dd d HH H mm ss`
/// - `hijri:PATTERN` — same, in the Umm al-Qura Hijri calendar
/// - `adddays:N` — date + N days (N may be negative), output `yyyy-MM-dd`
/// - `replace:FROM:TO`, `substr:START[:LEN]`
///
/// Inputs that do not fit a step (text into `serial`) pass through unchanged,
/// like the Phase 1 steps; the merge engine reports barcode problems.
FormatStep? variableStep(String name, List<String> args, String raw) {
  int intArg(int i, {int? fallback, int min = 0, int max = 1000000}) {
    final s = args.length > i ? args[i].trim() : '';
    if (s.isEmpty) {
      if (fallback != null) return fallback;
      throw FormatException('missing argument in "$raw"');
    }
    final v = int.tryParse(normalizeDigits(s));
    if (v == null || v < min || v > max) throw FormatException('bad argument in "$raw"');
    return v;
  }

  switch (name) {
    case 'pad' || 'padright':
      final n = intArg(0, min: 1, max: 100);
      final c = args.length > 1 && args[1].isNotEmpty ? args[1] : '0';
      if (c.runes.length != 1) throw FormatException('pad char must be one character in "$raw"');
      return name == 'pad' ? (s) => s.padLeft(n, c) : (s) => s.padRight(n, c);
    case 'serial':
      final start = _bigArg(args, 0, raw, required: true)!;
      final step = _bigArg(args, 1, raw) ?? BigInt.one;
      return (s) {
        final n = _bigOf(s);
        return n == null ? s : (start + (n - BigInt.one) * step).toString();
      };
    case 'add':
      final k = _bigArg(args, 0, raw, required: true)!;
      return (s) {
        final n = _bigOf(s);
        return n == null ? s : (n + k).toString();
      };
    case 'checkdigit':
      return (s) {
        final d = normalizeDigits(s.trim());
        if (!RegExp(r'^\d{1,40}$').hasMatch(d)) return s;
        return '$d${gtinCheckDigit(d)}';
      };
    case 'date' || 'hijri':
      final lang = args.length > 1 && (args.last == 'ar' || args.last == 'en') ? args.last : null;
      final pattern = (lang == null ? args : args.sublist(0, args.length - 1)).join(':');
      if (pattern.isEmpty) throw FormatException('$name needs a pattern in "$raw"');
      final hijri = name == 'hijri';
      final names = hijri
          ? hijriMonthsAr
          : (lang == 'en' ? gregorianMonthsEn : gregorianMonthsAr);
      return (s) {
        final d = parseLooseDate(s);
        if (d == null) return s;
        try {
          return formatDatePattern(hijri ? hijriParts(d) : gregorianParts(d), pattern, names);
        } on RangeError {
          return s;
        }
      };
    case 'adddays':
      final k = intArg(0, min: -100000, max: 100000);
      return (s) {
        final d = parseLooseDate(s);
        if (d == null) return s;
        // Calendar arithmetic on the date only (DST-safe).
        return isoDate(DateTime(d.year, d.month, d.day + k));
      };
    case 'replace':
      if (args.isEmpty || args[0].isEmpty) throw FormatException('replace needs FROM in "$raw"');
      final to = args.length > 1 ? args.sublist(1).join(':') : '';
      return (s) => s.replaceAll(args[0], to);
    case 'substr':
      final start = intArg(0, max: 10000);
      final len = args.length > 1 ? intArg(1, min: 1, max: 10000) : null;
      return (s) {
        final r = s.runes.toList();
        if (start >= r.length) return '';
        final end = len == null || start + len > r.length ? r.length : start + len;
        return String.fromCharCodes(r.sublist(start, end));
      };
  }
  return null;
}

BigInt? _bigArg(List<String> args, int i, String raw, {bool required = false}) {
  final s = args.length > i ? args[i].trim() : '';
  if (s.isEmpty) {
    if (required) throw FormatException('missing argument in "$raw"');
    return null;
  }
  final v = _bigOf(s);
  if (v == null) throw FormatException('bad number in "$raw"');
  return v;
}

BigInt? _bigOf(String s) {
  final d = normalizeDigits(s.trim());
  return RegExp(r'^[+-]?\d{1,40}$').hasMatch(d) ? BigInt.parse(d) : null;
}

/// Names of the system fields, re-exported for UIs.
const List<String> systemFieldNames = MergeContext.systemFieldNames;
