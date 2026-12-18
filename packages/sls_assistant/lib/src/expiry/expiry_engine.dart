import 'package:meta/meta.dart';
import 'package:sls_core/sls_core.dart';

/// Where a batch stands against its expiry date.
enum ExpiryState { ok, soon, expired }

/// A product batch with an expiry date (dates only, local calendar).
@immutable
class ExpiryBatch {
  const ExpiryBatch({
    required this.id,
    required this.productId,
    required this.productName,
    required this.expiry,
    this.batch,
    this.quantity,
    this.gtin,
  });

  final String id, productId, productName;
  final DateTime expiry;
  final String? batch;
  final int? quantity;
  final String? gtin;
}

@immutable
class ExpiryEntry {
  const ExpiryEntry(this.batch, this.state, this.daysLeft);
  final ExpiryBatch batch;
  final ExpiryState state;

  /// Days from today to the expiry date: 0 = expires today, negative = past.
  final int daysLeft;
}

DateTime _day(DateTime d) => DateTime(d.year, d.month, d.day);

/// Whole days from [today] to [expiry] (calendar days, DST-safe).
int daysUntil(DateTime expiry, DateTime today) =>
    DateTime.utc(expiry.year, expiry.month, expiry.day)
        .difference(DateTime.utc(today.year, today.month, today.day))
        .inDays;

/// `expired` once the expiry day has passed (a product is usable through
/// its expiry date), `soon` within [leadDays] (0 = only on the day).
ExpiryState expiryStateOf(DateTime expiry, DateTime today, int leadDays) {
  if (leadDays < 0) throw RangeError.value(leadDays, 'leadDays');
  final d = daysUntil(expiry, today);
  if (d < 0) return ExpiryState.expired;
  return d <= leadDays ? ExpiryState.soon : ExpiryState.ok;
}

/// Expired first, then soonest; ok batches only when [includeOk].
List<ExpiryEntry> expiryReport(
  Iterable<ExpiryBatch> batches,
  DateTime today, {
  required int leadDays,
  bool includeOk = false,
}) {
  final out = [
    for (final b in batches)
      ExpiryEntry(b, expiryStateOf(b.expiry, today, leadDays), daysUntil(b.expiry, today)),
  ].where((e) => includeOk || e.state != ExpiryState.ok).toList();
  out.sort((a, b) {
    final c = a.daysLeft.compareTo(b.daysLeft);
    return c != 0 ? c : a.batch.productName.compareTo(b.batch.productName);
  });
  return out;
}

/// A local notification to raise: one per batch and state, so a batch is
/// announced once when it becomes "soon" and once when it expires.
@immutable
class ExpiryNotice {
  const ExpiryNotice(this.entry);
  final ExpiryEntry entry;
  String get key => '${entry.batch.id}:${entry.state.name}';
}

/// Notices not yet in [alreadySent] (keys from [ExpiryNotice.key]).
List<ExpiryNotice> dueNotices(
  Iterable<ExpiryBatch> batches,
  DateTime today, {
  required int leadDays,
  required Set<String> alreadySent,
}) => [
  for (final e in expiryReport(batches, today, leadDays: leadDays))
    if (!alreadySent.contains(ExpiryNotice(e).key)) ExpiryNotice(e),
];

/// The date to ask the OS to notify on for [b]: [leadDays] before expiry
/// at [hour] o'clock, or today when that is already past.
DateTime notifyAt(ExpiryBatch b, DateTime now, int leadDays, {int hour = 9}) {
  final at = _day(b.expiry).subtract(Duration(days: leadDays)).add(Duration(hours: hour));
  return at.isBefore(now) ? now : at;
}

/// A bracketed GS1 element string for a product batch: (01) from the
/// product bar code when it is a GTIN, (17) expiry, (10) batch, (21)
/// serial; null without a valid GTIN. Throws [Gs1Exception] for a batch or
/// serial outside the GS1 rules.
String? gs1ForBatch({
  required String? gtin,
  DateTime? expiry,
  String? batch,
  String? serial,
  DateTime? today,
}) {
  final g = gtin == null ? null : gtin14(gtin);
  if (g == null) return null;
  final parts = <Gs1Element>[
    Gs1Element(Gs1Ais.gtin, g),
    if (expiry != null) Gs1Element(Gs1Ais.expiry, calendarToGs1Date(expiry, today: today)),
    if (batch != null && batch.isNotEmpty) Gs1Element(Gs1Ais.batch, batch),
    if (serial != null && serial.isNotEmpty) Gs1Element(Gs1Ais.serial, serial),
  ];
  return Gs1Message.validated(parts, today: today).bracketed;
}
