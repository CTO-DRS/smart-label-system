/// Excel date handling. Cells store dates as serial day numbers; the style's
/// number format says whether a number is a date.
library;

/// Built-in number format ids that are dates/times (ECMA-376 Part 1,
/// §18.8.30; 27–36 and 50–58 are the East-Asian date formats).
const Set<int> builtinDateFormats = {
  14, 15, 16, 17, 18, 19, 20, 21, 22, //
  27, 28, 29, 30, 31, 32, 33, 34, 35, 36, 45, 46, 47, 50, 51, 52, 53, 54, 55, 56, 57, 58,
};

/// Whether a custom format code shows a date or time: after removing quoted
/// literals, escapes and `[...]` sections (colours, locales, conditions),
/// it contains a y/d/h/s token. `m` alone is ambiguous and not counted.
bool isDateFormatCode(String code) {
  final cleaned = code
      .replaceAll(RegExp(r'"[^"]*"'), '')
      .replaceAll(RegExp(r'\\.'), '')
      .replaceAll(RegExp(r'\[(?![hms]+\])[^\]]*\]'), '')
      .toLowerCase();
  if (cleaned.contains('general')) return false;
  return RegExp(r'[ydhs]').hasMatch(cleaned.split(';').first);
}

/// Converts an Excel serial to `yyyy-MM-dd`, `HH:mm:ss` (serial < 1) or
/// `yyyy-MM-ddTHH:mm:ss`. Handles the 1900 leap-year bug (serial 60 is the
/// non-existent 1900-02-29, shown as 1900-02-28) and the 1904 system.
String excelSerialToIso(double serial, {bool date1904 = false}) {
  var days = serial.floor();
  var secs = ((serial - days) * 86400).round();
  if (secs >= 86400) {
    days += 1;
    secs -= 86400;
  }
  final time = '${_two(secs ~/ 3600)}:${_two(secs % 3600 ~/ 60)}:${_two(secs % 60)}';
  if (days == 0 && !date1904) return time;
  final DateTime d;
  if (date1904) {
    d = DateTime.utc(1904, 1, 1).add(Duration(days: days));
  } else if (days >= 61) {
    d = DateTime.utc(1899, 12, 30).add(Duration(days: days));
  } else if (days == 60) {
    d = DateTime.utc(1900, 2, 28);
  } else {
    d = DateTime.utc(1899, 12, 31).add(Duration(days: days));
  }
  final date = '${d.year.toString().padLeft(4, '0')}-${_two(d.month)}-${_two(d.day)}';
  return secs == 0 ? date : '${date}T$time';
}

String _two(int v) => v.toString().padLeft(2, '0');

/// Number cell text as people expect to see it: integers without `.0`
/// (also from `6.281007031233E+12`), other values to 15 significant digits
/// (Excel's display precision), so `0.30000000000000004` reads `0.3`.
String excelNumberText(String raw) {
  final v = double.tryParse(raw.trim());
  if (v == null || v.isNaN || v.isInfinite) return raw.trim();
  if (v == v.truncateToDouble() && v.abs() < 1e15) return v.toInt().toString();
  var s = v.toStringAsPrecision(15);
  if (s.contains('e')) return v.toString();
  if (s.contains('.')) s = s.replaceFirst(RegExp(r'\.?0+$'), '');
  return s;
}
