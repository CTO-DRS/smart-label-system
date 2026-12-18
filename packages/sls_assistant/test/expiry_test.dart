import 'package:sls_assistant/sls_assistant.dart';
import 'package:sls_core/sls_core.dart';
import 'package:test/test.dart';

ExpiryBatch b(String id, DateTime exp, {String name = 'منتج'}) =>
    ExpiryBatch(id: id, productId: 'p', productName: name, expiry: exp, batch: 'L$id');

void main() {
  final today = DateTime(2026, 12, 18, 15, 30);

  test('states: usable through the expiry day, soon within the lead time', () {
    expect(expiryStateOf(DateTime(2026, 12, 18), today, 7), ExpiryState.soon);
    expect(expiryStateOf(DateTime(2026, 12, 17), today, 7), ExpiryState.expired);
    expect(expiryStateOf(DateTime(2026, 12, 25), today, 7), ExpiryState.soon);
    expect(expiryStateOf(DateTime(2026, 12, 26), today, 7), ExpiryState.ok);
    expect(expiryStateOf(DateTime(2026, 12, 19), today, 0), ExpiryState.ok);
    expect(() => expiryStateOf(today, today, -1), throwsRangeError);
  });

  test('days across a month and year end', () {
    expect(daysUntil(DateTime(2027, 1, 2), today), 15);
    expect(daysUntil(DateTime(2026, 12, 1), today), -17);
  });

  test('report: expired first, then soonest; ok hidden unless asked', () {
    final all = [
      b('1', DateTime(2027, 3, 1)),
      b('2', DateTime(2026, 12, 20)),
      b('3', DateTime(2026, 12, 10)),
    ];
    final r = expiryReport(all, today, leadDays: 7);
    expect(r.map((e) => e.batch.id), ['3', '2']);
    expect(r.map((e) => e.state), [ExpiryState.expired, ExpiryState.soon]);
    expect(expiryReport(all, today, leadDays: 7, includeOk: true), hasLength(3));
  });

  test('notices: once per batch and state', () {
    final all = [b('2', DateTime(2026, 12, 20)), b('3', DateTime(2026, 12, 10))];
    final first = dueNotices(all, today, leadDays: 7, alreadySent: {});
    expect(first.map((n) => n.key), ['3:expired', '2:soon']);
    final again = dueNotices(all, today, leadDays: 7, alreadySent: first.map((n) => n.key).toSet());
    expect(again, isEmpty);
    // Later the soon batch expires: one new notice.
    final later = dueNotices(all, DateTime(2026, 12, 21), leadDays: 7, alreadySent: {'3:expired', '2:soon'});
    expect(later.single.key, '2:expired');
  });

  test('notify time: lead days before at 9:00, or now when already past', () {
    expect(notifyAt(b('1', DateTime(2027, 1, 10)), today, 7), DateTime(2027, 1, 3, 9));
    expect(notifyAt(b('1', DateTime(2026, 12, 20)), today, 7), today);
  });

  test('GS1 string for a batch: (01) (17) (10) (21)', () {
    expect(
      gs1ForBatch(gtin: '6281007031233', expiry: DateTime(2027, 6, 30), batch: 'L7', today: today),
      '(01)06281007031233(17)270630(10)L7',
    );
    expect(gs1ForBatch(gtin: 'SKU-1', expiry: DateTime(2027)), isNull);
    expect(
      () => gs1ForBatch(gtin: '6281007031233', batch: 'دفعة'),
      throwsA(isA<Gs1Exception>()),
    );
    final s = gs1ForBatch(gtin: '6281007031233', expiry: DateTime(2027, 6, 30), serial: 'S1', today: today)!;
    expect(Gs1Message.parseBracketed(s, today: today).segments, ['01062810070312331727063021S1']);
  });
}
