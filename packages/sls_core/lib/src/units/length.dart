/// Length handling for label documents.
///
/// Every coordinate and size in a [LabelDocument] is stored as an integer
/// number of **hundredths of a millimetre** ("hmm", 0.01 mm). Integers avoid
/// floating-point drift when elements are moved, snapped or serialized
/// repeatedly. Conversion to printer dots happens only at print time, with
/// the printer's own dpi.
library;

/// Number of hmm (0.01 mm) in one millimetre.
const int hmmPerMm = 100;

/// Number of hmm in one centimetre.
const int hmmPerCm = 1000;

/// Number of hmm in one inch (25.4 mm).
const int hmmPerInch = 2540;

/// A length expressed in hundredths of a millimetre.
///
/// Zero-cost wrapper around [int] so lengths cannot be mixed up with dots or
/// pixels by accident.
extension type const Hmm(int value) implements Comparable<num> {
  /// Converts millimetres to hmm, rounding half away from zero.
  factory Hmm.fromMm(num mm) {
    _checkFinite(mm, 'mm');
    return Hmm((mm * hmmPerMm).round());
  }

  /// Converts centimetres to hmm, rounding half away from zero.
  factory Hmm.fromCm(num cm) {
    _checkFinite(cm, 'cm');
    return Hmm((cm * hmmPerCm).round());
  }

  /// Converts printer dots at [dpi] to hmm.
  factory Hmm.fromDots(int dots, int dpi) {
    _checkDpi(dpi);
    return Hmm((dots * hmmPerInch / dpi).round());
  }

  /// This length in millimetres.
  double get mm => value / hmmPerMm;

  /// This length in centimetres.
  double get cm => value / hmmPerCm;

  /// This length in micrometres (the unit used by the database columns).
  int get um => value * 10;

  /// This length in whole printer dots at [dpi] (rounded to nearest).
  int toDots(int dpi) {
    _checkDpi(dpi);
    return (value * dpi / hmmPerInch).round();
  }

  Hmm operator +(Hmm other) => Hmm(value + other.value);
  Hmm operator -(Hmm other) => Hmm(value - other.value);
}

/// Common printer resolutions.
abstract final class Dpi {
  static const int dpi203 = 203;
  static const int dpi300 = 300;
  static const int dpi600 = 600;

  /// Dots per millimetre for [dpi] (203 dpi -> ~7.99, usually treated as 8).
  static double dotsPerMm(int dpi) {
    _checkDpi(dpi);
    return dpi / 25.4;
  }
}

/// Parses a user-entered millimetre string such as `"12.5"`, `"12,5"` or
/// Arabic-Indic digits `"١٢٫٥"` into hmm. Returns `null` if invalid.
Hmm? parseMm(String input) {
  final normalized = normalizeDigits(input.trim()).replaceAll('٫', '.').replaceAll(',', '.');
  if (normalized.isEmpty) return null;
  final v = double.tryParse(normalized);
  if (v == null || !v.isFinite) return null;
  return Hmm.fromMm(v);
}

/// Formats [hmm] as millimetres with at most 2 decimals, trimming zeros.
String formatMm(Hmm hmm) {
  final s = hmm.mm.toStringAsFixed(2);
  return s.contains('.') ? s.replaceFirst(RegExp(r'\.?0+$'), '') : s;
}

/// Replaces Arabic-Indic (٠-٩) and Eastern Arabic-Indic (۰-۹) digits with
/// ASCII digits.
String normalizeDigits(String input) {
  final buf = StringBuffer();
  for (final r in input.runes) {
    if (r >= 0x0660 && r <= 0x0669) {
      buf.writeCharCode(0x30 + r - 0x0660);
    } else if (r >= 0x06F0 && r <= 0x06F9) {
      buf.writeCharCode(0x30 + r - 0x06F0);
    } else {
      buf.writeCharCode(r);
    }
  }
  return buf.toString();
}

void _checkFinite(num v, String name) {
  if (v is double && !v.isFinite) {
    throw ArgumentError.value(v, name, 'must be finite');
  }
}

void _checkDpi(int dpi) {
  if (dpi < 50 || dpi > 2400) {
    throw RangeError.range(dpi, 50, 2400, 'dpi');
  }
}
