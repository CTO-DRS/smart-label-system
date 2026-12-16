import 'package:hijri/hijri_calendar.dart';

/// Gregorian month names (Arabic, as used in the Gulf/Levant) for `MMMM`.
const gregorianMonthsAr = [
  'يناير', 'فبراير', 'مارس', 'أبريل', 'مايو', 'يونيو', //
  'يوليو', 'أغسطس', 'سبتمبر', 'أكتوبر', 'نوفمبر', 'ديسمبر',
];

const gregorianMonthsEn = [
  'January', 'February', 'March', 'April', 'May', 'June', //
  'July', 'August', 'September', 'October', 'November', 'December',
];

const hijriMonthsAr = [
  'محرم', 'صفر', 'ربيع الأول', 'ربيع الآخر', 'جمادى الأولى', 'جمادى الآخرة', //
  'رجب', 'شعبان', 'رمضان', 'شوال', 'ذو القعدة', 'ذو الحجة',
];

final RegExp _isoDate = RegExp(
  r'^(\d{4})-(\d{1,2})-(\d{1,2})(?:[T ](\d{1,2}):(\d{2})(?::(\d{2}))?)?$',
);
final RegExp _dmy = RegExp(r'^(\d{1,2})[/.](\d{1,2})[/.](\d{4})$');

/// Parses `yyyy-MM-dd[THH:mm[:ss]]` or `dd/MM/yyyy` (also with `.`), with
/// Arabic-Indic digits allowed. Returns a local wall-clock [DateTime] or
/// `null`. Invalid calendar dates (31 Feb) are rejected.
DateTime? parseLooseDate(String input) {
  final s = _latin(input.trim());
  int p(String? g) => g == null ? 0 : int.parse(g);
  DateTime? out;
  int y, mo, d;
  var m = _isoDate.firstMatch(s);
  if (m != null) {
    y = p(m.group(1));
    mo = p(m.group(2));
    d = p(m.group(3));
    out = DateTime(y, mo, d, p(m.group(4)), p(m.group(5)), p(m.group(6)));
  } else if ((m = _dmy.firstMatch(s)) != null) {
    y = p(m!.group(3));
    mo = p(m.group(2));
    d = p(m.group(1));
    out = DateTime(y, mo, d);
  } else {
    return null;
  }
  if (out.year != y || out.month != mo || out.day != d) return null;
  return out;
}

String _latin(String s) {
  final b = StringBuffer();
  for (final r in s.runes) {
    if (r >= 0x0660 && r <= 0x0669) {
      b.writeCharCode(0x30 + r - 0x0660);
    } else if (r >= 0x06F0 && r <= 0x06F9) {
      b.writeCharCode(0x30 + r - 0x06F0);
    } else {
      b.writeCharCode(r);
    }
  }
  return b.toString();
}

/// Calendar fields used by [formatDatePattern].
typedef DateParts = ({int year, int month, int day, int hour, int minute, int second});

DateParts gregorianParts(DateTime d) =>
    (year: d.year, month: d.month, day: d.day, hour: d.hour, minute: d.minute, second: d.second);

/// Umm al-Qura Hijri date (the official calendar in Saudi Arabia) via the
/// pure-Dart `hijri` package, valid for 1356–1500 AH (1937–2077 CE).
/// Throws [RangeError] outside that range.
DateParts hijriParts(DateTime d) {
  final day = DateTime(d.year, d.month, d.day);
  if (day.year < 1937 || day.year > 2076) {
    throw RangeError('Hijri conversion supports 1937–2076 only');
  }
  final h = HijriCalendar.fromDate(day);
  return (
    year: h.hYear,
    month: h.hMonth,
    day: h.hDay,
    hour: d.hour,
    minute: d.minute,
    second: d.second,
  );
}

final RegExp _token = RegExp(r"yyyy|yy|MMMM|MM|M|dd|d|HH|H|mm|ss|'[^']*'");

/// Formats [parts] with tokens `yyyy yy MMMM MM M dd d HH H mm ss`; text in
/// single quotes is literal. [monthNames] supplies `MMMM`.
String formatDatePattern(DateParts parts, String pattern, List<String> monthNames) {
  String two(int v) => v.toString().padLeft(2, '0');
  return pattern.replaceAllMapped(_token, (m) {
    final t = m.group(0)!;
    return switch (t) {
      'yyyy' => parts.year.toString().padLeft(4, '0'),
      'yy' => two(parts.year % 100),
      'MMMM' => monthNames[parts.month - 1],
      'MM' => two(parts.month),
      'M' => '${parts.month}',
      'dd' => two(parts.day),
      'd' => '${parts.day}',
      'HH' => two(parts.hour),
      'H' => '${parts.hour}',
      'mm' => two(parts.minute),
      'ss' => two(parts.second),
      _ => t.substring(1, t.length - 1),
    };
  });
}
