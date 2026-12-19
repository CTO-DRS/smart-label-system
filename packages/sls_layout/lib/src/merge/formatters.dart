import 'package:sls_core/sls_core.dart';

import '../variables/dates.dart';
import '../variables/variable_steps.dart';

/// One step of a format pipeline.
typedef FormatStep = String Function(String input);

/// Parses and applies formatter pipelines such as `"trim|upper"`,
/// `"price:2"`, `"minor:2|currency:SAR:2:ar"`.
///
/// Supported steps:
/// - `trim`, `upper`, `lower`, `title`
/// - `price[:decimals]` — numeric value rounded half-up (default 2)
/// - `minor[:decimals]` — integer minor units (e.g. halalas) to decimal
/// - `currency:CODE[:decimals][:ar]` — number + ISO code, or Arabic symbol
/// - `prefix:TEXT`, `suffix:TEXT`, `default:TEXT`, `maxlen:N`
/// - `digits:arabic` / `digits:latin`
/// - Phase 3 variable-data steps: see `variableStep` (`pad`, `serial`,
///   `checkdigit`, `date`, `hijri`, `adddays`, …)
///
/// Unknown steps or bad arguments throw [FormatException] at parse time, so
/// a design cannot be saved with a broken binding format.
class FormatPipeline {
  FormatPipeline._(this.spec, this._steps, this.defaultText);

  factory FormatPipeline.parse(String? spec) {
    if (spec == null || spec.trim().isEmpty) {
      return FormatPipeline._('', const [], null);
    }
    final steps = <FormatStep>[];
    String? def;
    for (final raw in spec.split('|')) {
      final parts = raw.trimLeft().split(':');
      final name = parts.first.trim().toLowerCase();
      // Text arguments keep their spaces ('prefix:LOT ', 'suffix: كجم').
      final text = name == 'prefix' || name == 'suffix' || name == 'default';
      final args = [for (final a in parts.sublist(1)) text ? a : a.trim()];
      if (name == 'default') {
        def = args.join(':');
        continue;
      }
      steps.add(_step(name, args, raw));
    }
    return FormatPipeline._(spec, steps, def);
  }

  /// Returns `null` instead of throwing.
  static FormatPipeline? tryParse(String? spec) {
    try {
      return FormatPipeline.parse(spec);
    } on FormatException {
      return null;
    }
  }

  final String spec;
  final List<FormatStep> _steps;
  final String? defaultText;

  String apply(String input) {
    if (input.isEmpty && defaultText != null) return defaultText!;
    var v = input;
    for (final s in _steps) {
      v = s(v);
    }
    return v;
  }
}

const Map<String, String> arabicCurrencySymbols = {
  'SAR': 'ر.س',
  'YER': 'ر.ي',
  'AED': 'د.إ',
  'KWD': 'د.ك',
  'QAR': 'ر.ق',
  'OMR': 'ر.ع',
  'BHD': 'د.ب',
  'EGP': 'ج.م',
  'USD': r'$',
};

FormatStep _step(String name, List<String> args, String raw) {
  int intArg(int i, int fallback, {int max = 10}) {
    if (args.length <= i || args[i].isEmpty) return fallback;
    final v = int.tryParse(args[i]);
    if (v == null || v < 0 || v > max) {
      throw FormatException('bad argument in "$raw"');
    }
    return v;
  }

  switch (name) {
    case 'trim':
      return (s) => s.trim();
    case 'upper':
      return (s) => s.toUpperCase();
    case 'lower':
      return (s) => s.toLowerCase();
    case 'title':
      return (s) => s
          .split(' ')
          .map((w) => w.isEmpty ? w : w[0].toUpperCase() + w.substring(1).toLowerCase())
          .join(' ');
    case 'price':
      final d = intArg(0, 2);
      return (s) => formatDecimal(s, d) ?? s;
    case 'minor':
      final d = intArg(0, 2);
      return (s) => minorToDecimal(s, d) ?? s;
    case 'currency':
      if (args.isEmpty || !RegExp(r'^[A-Z]{3}$').hasMatch(args[0])) {
        throw FormatException('currency needs ISO code in "$raw"');
      }
      final code = args[0];
      final d = intArg(1, 2);
      final ar = args.length > 2 && args[2] == 'ar';
      return (s) {
        final n = formatDecimal(s, d);
        if (n == null) return s;
        return '$n ${ar ? (arabicCurrencySymbols[code] ?? code) : code}';
      };
    case 'prefix':
      final t = args.join(':');
      return (s) => s.isEmpty ? s : '$t$s';
    case 'suffix':
      final t = args.join(':');
      return (s) => s.isEmpty ? s : '$s$t';
    case 'maxlen':
      final n = intArg(0, 0, max: 10000);
      if (n == 0) throw FormatException('maxlen needs N in "$raw"');
      return (s) => s.runes.length <= n ? s : String.fromCharCodes(s.runes.take(n));
    case 'gs1date':
      // A date (yyyy-MM-dd, dd/MM/yyyy or YYMMDD) as GS1 YYMMDD.
      return (s) {
        final t = normalizeDigits(s.trim());
        if (RegExp(r'^\d{6}$').hasMatch(t)) return t;
        final d = parseLooseDate(t);
        if (d == null) return s;
        try {
          return calendarToGs1Date(d);
        } on RangeError {
          return s;
        }
      };
    case 'gtin14':
      return (s) => gtin14(normalizeDigits(s.trim())) ?? s;
    case 'digits':
      final mode = args.isEmpty ? '' : args[0];
      if (mode == 'arabic') return toArabicDigits;
      if (mode == 'latin') return normalizeDigits;
      throw FormatException('digits needs arabic|latin in "$raw"');
    default:
      return variableStep(name, args, raw) ??
          (throw FormatException('unknown formatter "$name"'));
  }
}

final RegExp _decimal = RegExp(r'^([+-]?)(\d+)(?:\.(\d+))?$');

/// Rounds a decimal string half-up to [decimals] places using exact integer
/// arithmetic (no binary floating point). Accepts Arabic-Indic digits and
/// `٫`/`,` as decimal separator. Returns `null` if not a number.
String? formatDecimal(String input, int decimals) {
  final s = normalizeDigits(input.trim()).replaceAll('٫', '.').replaceAll(',', '.');
  final m = _decimal.firstMatch(s);
  if (m == null) return null;
  final neg = m.group(1) == '-';
  final frac = m.group(3) ?? '';
  final scaled = BigInt.parse(m.group(2)! + frac);
  final shift = frac.length - decimals;
  BigInt v;
  if (shift > 0) {
    final div = BigInt.from(10).pow(shift);
    v = (scaled + div ~/ BigInt.two) ~/ div;
  } else {
    v = scaled * BigInt.from(10).pow(-shift);
  }
  var digits = v.toString().padLeft(decimals + 1, '0');
  if (decimals > 0) {
    digits =
        '${digits.substring(0, digits.length - decimals)}.'
        '${digits.substring(digits.length - decimals)}';
  }
  return (neg && v != BigInt.zero) ? '-$digits' : digits;
}

/// Converts integer minor units ("1250") to a decimal string ("12.50").
String? minorToDecimal(String input, int decimals) {
  final s = normalizeDigits(input.trim());
  if (!RegExp(r'^[+-]?\d+$').hasMatch(s)) return null;
  final neg = s.startsWith('-');
  final digits = s.replaceFirst(RegExp(r'^[+-]'), '');
  final scaled = digits.padLeft(decimals + 1, '0');
  final whole = decimals == 0 ? scaled : scaled.substring(0, scaled.length - decimals);
  final frac = decimals == 0 ? '' : '.${scaled.substring(scaled.length - decimals)}';
  final out = '${BigInt.parse(whole)}$frac';
  return neg && BigInt.parse(digits) != BigInt.zero ? '-$out' : out;
}

/// ASCII digits to Arabic-Indic digits; `.` becomes `٫`.
String toArabicDigits(String s) {
  final b = StringBuffer();
  for (final c in s.codeUnits) {
    if (c >= 48 && c <= 57) {
      b.writeCharCode(0x0660 + c - 48);
    } else if (c == 46) {
      b.write('٫');
    } else {
      b.writeCharCode(c);
    }
  }
  return b.toString();
}
