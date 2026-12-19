@Timeout(Duration(minutes: 2))
library;

import 'dart:convert';
import 'dart:math';
import 'dart:typed_data';

import 'package:crypto/crypto.dart';
import 'package:sls_team/sls_team.dart';
import 'package:test/test.dart';

/// Seeded fuzz tests for the sync-bundle parser (`*.slsync`): only
/// [SyncBundleException] (shown in Arabic by the app) may escape, quickly.
void main() {
  const f = SyncFilter();
  final good = SyncBundle(
    deviceId: 'A',
    deviceName: 'الكاشير \u202Eأ\u202C',
    createdAt: DateTime.utc(2026, 12, 19),
    records: [
      for (var i = 0; i < 5; i++)
        SyncRecord(
          kind: 'design',
          id: 'd$i',
          version: i + 1,
          updatedAt: DateTime.utc(2026),
          deviceId: 'A',
          data: {'name': 'سعر $i', 'n': i},
        ),
    ],
  ).encode();

  void survives(String what, List<int> b) {
    final sw = Stopwatch()..start();
    try {
      SyncBundle.decode(b, f);
    } on SyncBundleException catch (e) {
      expect(e.code, isNotEmpty);
    } catch (e, st) {
      fail('$what: unexpected ${e.runtimeType}: $e\n$st');
    }
    expect(sw.elapsed, lessThan(const Duration(seconds: 5)), reason: what);
  }

  for (final seed in [5, 23, 2026]) {
    test('random, truncated, flipped (seed $seed)', () {
      final r = Random(seed);
      for (var i = 0; i < 60; i++) {
        survives('random $i', List.generate(r.nextInt(2000), (_) => r.nextInt(256)));
        survives('cut $i', good.sublist(0, r.nextInt(good.length)));
        final b = Uint8List.fromList(good);
        for (var j = 0; j < 1 + r.nextInt(6); j++) {
          b[r.nextInt(b.length)] = r.nextInt(256);
        }
        survives('flip $i', b);
        survives('bom $i', [0xEF, 0xBB, 0xBF, ...good]);
      }
    });
  }

  test('valid checksum over hostile records', () {
    final j = jsonDecode(utf8.decode(good)) as Map<String, Object?>;
    final rec = (j['records'] as List).first as Map<String, Object?>;
    final bad = <Object?>[null, -1, 'x' * 50000, [], {}, true, 1.5, '2026-99-99'];
    for (final k in rec.keys) {
      for (final v in bad) {
        final recs = [{...rec, k: v}];
        // Recompute the checksum the way a forger would, so parsing goes deep.
        final sum = sha256.convert(utf8.encode(canonicalJson(recs))).toString();
        survives('$k=$v', utf8.encode(jsonEncode({...j, 'records': recs, 'sha256': sum})));
      }
    }
    for (final top in ['records', 'device', 'version', 'format', 'createdAt', 'deviceName']) {
      for (final v in bad) {
        survives('$top=$v', utf8.encode(jsonEncode({...j, top: v})));
      }
    }
    survives('deep', utf8.encode('${'[' * 5000}${']' * 5000}'));
  });
}
