/// GS1 dates `YYMMDD` for AIs (11), (13), (15), (17).
///
/// Century: GS1 General Specifications R26.0 §7.12 "Determination of
/// century in dates" (Figure 7.12-1): subtract the current two-digit year
/// from YY; 51…99 → previous century, −50…−99 → next century, otherwise
/// the current one (so a date covers 49 years back to 50 years ahead).
/// Day `00`: GenSpecs §3.4.2 (and §3.4.4–§3.4.6): "if it is not necessary
/// to specify the day, the field must be filled with two zeroes … the
/// resultant data string SHALL be interpreted as the last day of the noted
/// month including any adjustment for leap years".
library;

/// The calendar date [yymmdd] stands for, or null when it is not a date
/// (`MM` 01–12, `DD` 00 or a real day of that month). [today] fixes the
/// century window (defaults to now).
DateTime? gs1DateToCalendar(String yymmdd, {DateTime? today}) {
  if (!RegExp(r'^\d{6}$').hasMatch(yymmdd)) return null;
  final yy = int.parse(yymmdd.substring(0, 2));
  final mm = int.parse(yymmdd.substring(2, 4));
  final dd = int.parse(yymmdd.substring(4, 6));
  if (mm < 1 || mm > 12) return null;
  final year = gs1Year(yy, today ?? DateTime.now());
  final last = DateTime(year, mm + 1, 0).day;
  if (dd > last) return null;
  return DateTime(year, mm, dd == 0 ? last : dd);
}

/// Full year for a two-digit [yy] per §7.12, relative to [today].
int gs1Year(int yy, DateTime today) {
  final cur = today.year % 100;
  final century = today.year - cur;
  final diff = yy - cur;
  if (diff >= 51) return century - 100 + yy;
  if (diff <= -50) return century + 100 + yy;
  return century + yy;
}

/// `YYMMDD` for [d]. Throws [RangeError] when [d] is outside the §7.12
/// window around [today] (it would read back as another century).
String calendarToGs1Date(DateTime d, {DateTime? today, bool dayZero = false}) {
  final yy = d.year % 100;
  final now = today ?? DateTime.now();
  if (gs1Year(yy, now) != d.year) {
    throw RangeError('${d.year} is outside the GS1 century window of ${now.year}');
  }
  String two(int v) => v.toString().padLeft(2, '0');
  return '${two(yy)}${two(d.month)}${dayZero ? '00' : two(d.day)}';
}
