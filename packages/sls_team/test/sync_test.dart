import 'dart:convert';

import 'package:sls_team/sls_team.dart';
import 'package:test/test.dart';

typedef Cur = Map<String, ({String kind, String id, Map<String, Object?> data})>;

/// A device: its "tables" (key → data) and its ledger.
class Dev {
  Dev(this.id) : ledger = SyncLedger(id);
  final String id;
  final SyncLedger ledger;
  final Map<String, Map<String, Object?>> rows = {};
  var now = DateTime.utc(2026, 12, 19);

  Cur get cur => {
    for (final MapEntry(:key, :value) in rows.entries)
      key: (kind: key.split('/').first, id: key.split('/').last, data: value),
  };
  List<SyncRecord> snapshot() {
    now = now.add(const Duration(seconds: 1));
    return ledger.observe(cur, now);
  }

  /// One-way pull of [other]'s records; returns the merge.
  MergeResult pull(Dev other) {
    final m = mergeRecords(snapshot(), other.snapshot());
    for (final r in m.apply) {
      r.deleted ? rows.remove(r.key) : rows[r.key] = r.data!;
      ledger.accept(r);
    }
    return m;
  }

  void syncWith(Dev other) {
    pull(other);
    other.pull(this);
  }
}

void main() {
  test('canonical JSON and hash ignore key order', () {
    expect(
      canonicalJson({
        'b': 1,
        'a': {
          'd': 2,
          'c': [
            3,
            {'z': 1, 'y': 2},
          ],
        },
      }),
      '{"a":{"c":[3,{"y":2,"z":1}],"d":2},"b":1}',
    );
    expect(dataHash({'a': 1, 'b': 2}), dataHash({'b': 2, 'a': 1}));
    expect(dataHash(null), isNot(dataHash({})));
  });

  test('ledger stamps new, changed and deleted records once', () {
    final d = Dev('A')..rows['product/p1'] = {'name': 'شاي'};
    final first = d.snapshot();
    expect(first.single.version, 1);
    expect(d.snapshot().single.version, 1, reason: 'no change, no new version');
    d.rows['product/p1'] = {'name': 'شاي أخضر'};
    expect(d.snapshot().single.version, 2);
    d.rows.remove('product/p1');
    final t = d.snapshot().single;
    expect(t.deleted, isTrue);
    expect(t.version, 3);
    expect(d.snapshot().single.version, 3, reason: 'tombstone stamped once');
    d.rows['product/p1'] = {'name': 'back'};
    expect(d.snapshot().single.version, 4);
  });

  test('two devices converge; merging again is a no-op (idempotent)', () {
    final a = Dev('A')..rows['design/d1'] = {'n': 1};
    final b = Dev('B')..rows['product/p1'] = {'n': 2};
    a.syncWith(b);
    expect(a.rows, b.rows);
    expect(a.rows.keys, containsAll(['design/d1', 'product/p1']));
    final again = mergeRecords(a.snapshot(), b.snapshot());
    expect(again.isEmpty, isTrue);
    expect(again.unchanged, 2);
    expect(a.pull(b).apply, isEmpty);
  });

  test('a later edit wins; concurrent edits are reported and resolved the same on both sides', () {
    final a = Dev('A')..rows['product/p1'] = {'price': 1};
    final b = Dev('B');
    a.syncWith(b);
    a.rows['product/p1'] = {'price': 2};
    a.now = a.now.add(const Duration(minutes: 1));
    b.rows['product/p1'] = {'price': 3};
    b.now = b.now.add(const Duration(minutes: 2)); // B edited later
    final m = mergeRecords(a.snapshot(), b.snapshot());
    expect(m.conflicts, ['product/p1']);
    final m2 = mergeRecords(b.snapshot(), a.snapshot());
    expect(m2.conflicts, ['product/p1']);
    a.syncWith(b);
    expect(a.rows['product/p1'], {'price': 3});
    expect(b.rows['product/p1'], {'price': 3});
  });

  test('a record edited twice beats a newer clock with one edit (version first)', () {
    final a = Dev('A')..rows['design/d'] = {'v': 0};
    final b = Dev('B');
    a.syncWith(b);
    a.rows['design/d'] = {'v': 1};
    a.snapshot();
    a.rows['design/d'] = {'v': 2};
    b.rows['design/d'] = {'v': 'b'};
    b.now = b.now.add(const Duration(hours: 1));
    a.syncWith(b);
    expect(b.rows['design/d'], {'v': 2});
  });

  test('deletes spread as tombstones and are not resurrected', () {
    final a = Dev('A')..rows['product/p1'] = {'n': 1};
    final b = Dev('B');
    a.syncWith(b);
    b.rows.remove('product/p1');
    b.syncWith(a);
    expect(a.rows, isEmpty);
    a.syncWith(b);
    expect(a.rows, isEmpty);
    expect(b.rows, isEmpty);
    // A new edit after the delete brings it back on purpose.
    a.rows['product/p1'] = {'n': 2};
    a.syncWith(b);
    expect(b.rows['product/p1'], {'n': 2});
  });

  test('three devices converge in any order', () {
    final a = Dev('A')..rows['design/x'] = {'a': 1};
    final b = Dev('B')..rows['design/x'] = {'b': 1};
    final c = Dev('C')..rows['product/y'] = {'c': 1};
    a.syncWith(b);
    b.syncWith(c);
    c.syncWith(a);
    a.syncWith(b);
    expect(a.rows, b.rows);
    expect(b.rows, c.rows);
  });

  test('ledger JSON round trip and tombstone purge', () {
    final a = Dev('A')..rows['product/p'] = {'n': 1};
    a.snapshot();
    a.rows.clear();
    a.snapshot();
    final l = SyncLedger.fromJson((jsonDecode(jsonEncode(a.ledger.toJson())) as Map).cast());
    expect(l['product/p']!.deleted, isTrue);
    expect(l.purgeTombstones(DateTime.utc(2026, 12, 18)), 0);
    expect(l.purgeTombstones(DateTime.utc(2027, 7, 1)), 1);
  });

  group('filter and bundle', () {
    const f = SyncFilter(settingPrefixes: ['ui.', 'editor.', 'approval.']);
    test('secrets, PINs, users and LAN pairing never pass', () {
      expect(f.allows('setting', 'ui.theme_mode'), isTrue);
      expect(f.allows('setting', 'editor.snap_enabled'), isTrue);
      expect(f.allows('setting', 'editor.mapping'), isTrue);
      for (final k in [
        'team.users',
        'lan.host_enabled',
        'lan.client_host',
        'ui.api_token',
        'editor.secret',
        'ui.pin',
        'ui.admin_pin',
        'sync.ledger',
        'editor.recovery',
        'scan.off_lookup',
      ]) {
        expect(f.allows('setting', k), isFalse, reason: k);
      }
      expect(f.allows('user', 'u1'), isFalse);
      expect(f.allows('design', 'd1'), isTrue);
    });

    SyncBundle bundle(List<SyncRecord> r) => SyncBundle(
      deviceId: 'A',
      deviceName: 'الكاشير',
      createdAt: DateTime.utc(2026, 12, 19),
      records: r,
    );

    test('round trip; foreign kinds and secret settings are dropped on import', () {
      final recs = [
        SyncRecord(
          kind: 'design',
          id: 'd1',
          version: 1,
          updatedAt: DateTime.utc(2026),
          deviceId: 'A',
          data: {'name': 'سعر'},
        ),
        SyncRecord(
          kind: 'setting',
          id: 'lan.host_enabled',
          version: 1,
          updatedAt: DateTime.utc(2026),
          deviceId: 'A',
          data: {'v': true},
        ),
        SyncRecord(
          kind: 'user',
          id: 'u1',
          version: 1,
          updatedAt: DateTime.utc(2026),
          deviceId: 'A',
          data: {'pin': 'x'},
        ),
        SyncRecord(
          kind: 'product',
          id: 'p1',
          version: 2,
          updatedAt: DateTime.utc(2026),
          deviceId: 'A',
        ),
      ];
      final b = bundle(recs);
      expect(b.fileName, 'sls-A.slsync');
      final back = SyncBundle.decode(b.encode(), f);
      expect(back.deviceName, 'الكاشير');
      expect(back.records.map((r) => r.key), ['design/d1', 'product/p1']);
      expect(back.records.first, recs.first);
      expect(back.records.last.deleted, isTrue);
    });

    test('damaged, foreign or newer files are refused', () {
      final bytes = bundle([
        SyncRecord(
          kind: 'design',
          id: 'd1',
          version: 1,
          updatedAt: DateTime.utc(2026),
          deviceId: 'A',
          data: {'name': 'x'},
        ),
      ]).encode();
      final j = jsonDecode(utf8.decode(bytes)) as Map<String, Object?>;
      Matcher code(String c) =>
          throwsA(isA<SyncBundleException>().having((e) => e.code, 'code', c));
      final tampered = {
        ...j,
        'records': [
          {
            ...((j['records']! as List).first as Map),
            'data': {'name': 'y'},
          },
        ],
      };
      expect(() => SyncBundle.decode(utf8.encode(jsonEncode(tampered)), f), code('checksum'));
      expect(
        () => SyncBundle.decode(utf8.encode(jsonEncode({...j, 'version': 2})), f),
        code('version'),
      );
      expect(() => SyncBundle.decode(utf8.encode('{"format":"x"}'), f), code('not_bundle'));
      expect(() => SyncBundle.decode(utf8.encode('not json'), f), code('not_bundle'));
      final badRec = {
        ...j,
        'records': [
          {'kind': 'design'},
        ],
      };
      expect(
        () => SyncBundle.decode(utf8.encode(jsonEncode(badRec)), f),
        throwsA(isA<SyncBundleException>()),
      );
    });
  });
}
