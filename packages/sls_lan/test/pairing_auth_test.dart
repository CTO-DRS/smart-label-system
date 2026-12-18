import 'dart:convert';
import 'dart:io';
import 'dart:math';

import 'package:sls_lan/sls_lan.dart';
import 'package:test/test.dart';

void main() {
  group('PIN', () {
    test('six digits, leading zeros kept', () {
      final pins = List.generate(200, (_) => generatePin(Random(7)));
      expect(pins.every(isValidPin), isTrue);
      expect(generatePin(_Fixed(0)), '000000');
    });
    test('validation', () {
      expect(isValidPin('042113'), isTrue);
      for (final bad in ['', '12345', '1234567', '12a456', ' 12345', '١٢٣٤٥٦']) {
        expect(isValidPin(bad), isFalse, reason: bad);
      }
    });
    test('constant-time equality', () {
      expect(constantTimeEquals('123456', '123456'), isTrue);
      expect(constantTimeEquals('123456', '123457'), isFalse);
      expect(constantTimeEquals('123456', '12345'), isFalse);
    });
  });

  group('QR payload ip:port:pin', () {
    test('round trip', () {
      const p = PairingPayload('192.168.1.20', 8787, '042113');
      expect(p.encode(), '192.168.1.20:8787:042113');
      expect(PairingPayload.tryParse(' 192.168.1.20:8787:042113\n'), p);
    });
    test('rejects malformed or public addresses', () {
      for (final bad in [
        '192.168.1.20:8787',
        '192.168.1.20:8787:04211',
        '192.168.1.20:0:042113',
        '192.168.1.20:70000:042113',
        '8.8.8.8:8787:042113',
        'example.com:8787:042113',
        'http://192.168.1.20:8787/042113',
        '',
      ]) {
        expect(PairingPayload.tryParse(bad), isNull, reason: bad);
      }
    });
  });

  test('LAN address ranges', () {
    bool lan(String s) => isLanAddress(InternetAddress(s));
    for (final ok in [
      '127.0.0.1',
      '10.0.0.5',
      '172.16.0.1',
      '172.31.255.1',
      '192.168.0.10',
      '169.254.3.4',
      '::1',
      'fe80::1',
      'fd12:3456::1',
      '::ffff:192.168.1.2',
    ]) {
      expect(lan(ok), isTrue, reason: ok);
    }
    for (final no in [
      '8.8.8.8',
      '172.32.0.1',
      '172.15.0.1',
      '100.64.0.1',
      '2001:4860::8888',
      '::ffff:8.8.8.8',
    ]) {
      expect(lan(no), isFalse, reason: no);
    }
  });

  group('trusted devices and request signing', () {
    test('issue, persist, revoke', () {
      var changes = 0;
      final r = DeviceRegistry(random: Random(1), clock: () => DateTime.utc(2026, 12, 18))
        ..onChanged = () => changes++;
      final (a, sa) = r.issue('هاتف أحمد');
      final (b, _) = r.issue('هاتف سارة');
      expect(a.id, isNot(b.id));
      expect(sa.length, greaterThanOrEqualTo(43));
      expect(changes, 2);
      final back = DeviceRegistry()
        ..load([for (final d in r.devices) TrustedDevice.fromJson(d.toJson())], r.secrets);
      expect(back.secretFor(a.id), sa);
      expect(back.device(b.id)!.name, 'هاتف سارة');
      back.load(r.devices, {a.id: sa});
      expect(back.count, 1, reason: 'a device without its secret is dropped');
      r.revoke(a.id);
      expect(r.secretFor(a.id), isNull);
      r.revokeAll();
      expect(r.count, 0);
    });

    test('signature binds method, path, time, nonce and body; replays fail', () {
      var now = DateTime.utc(2026, 12, 18, 12);
      final reg = DeviceRegistry(clock: () => now);
      final (d, secret) = reg.issue('هاتف');
      final v = RequestVerifier(reg, clock: () => now);
      final t = now.millisecondsSinceEpoch;
      final body = utf8.encode('{"copies":1}');
      String sig({String path = '/v1/jobs', List<int>? b, int? time, String nonce = 'n0nce-001'}) =>
          signRequest(
            secret: secret,
            method: 'POST',
            path: path,
            timeMs: time ?? t,
            nonce: nonce,
            body: b ?? body,
          );
      String? check({String? s, String nonce = 'n0nce-001', int? time, List<int>? b, String? id}) =>
          v.verify(
            method: 'POST',
            path: '/v1/jobs',
            device: id ?? d.id,
            time: '${time ?? t}',
            nonce: nonce,
            signature: s ?? sig(nonce: nonce, time: time),
            body: b ?? body,
          );
      expect(check(), d.id);
      expect(check(), isNull, reason: 'same nonce again = replay');
      expect(
        check(nonce: 'n0nce-002', b: utf8.encode('{"copies":9}')),
        isNull,
        reason: 'body',
      );
      expect(
        check(
          nonce: 'n0nce-003',
          s: sig(path: '/v1/printers', nonce: 'n0nce-003'),
        ),
        isNull,
      );
      expect(check(nonce: 'n0nce-004', id: 'someone'), isNull);
      final old = now.subtract(const Duration(minutes: 6)).millisecondsSinceEpoch;
      expect(
        check(nonce: 'n0nce-005', time: old),
        isNull,
        reason: 'outside ±5 min',
      );
      expect(
        check(
          nonce: 'short',
          s: sig(nonce: 'short'),
        ),
        isNull,
      );
      now = now.add(const Duration(minutes: 1));
      expect(reg.device(d.id)!.lastSeen, DateTime.utc(2026, 12, 18, 12));
      reg.revoke(d.id);
      expect(
        check(
          nonce: 'n0nce-006',
          s: sig(nonce: 'n0nce-006'),
        ),
        isNull,
        reason: 'revoked',
      );
    });
  });

  group('rate limit and PIN lockout', () {
    test('sliding window per peer', () {
      var now = DateTime(2026, 12, 17, 10);
      final r = RateLimiter(max: 3, window: const Duration(minutes: 1), clock: () => now);
      expect([for (var i = 0; i < 4; i++) r.allow('a')], [true, true, true, false]);
      expect(r.allow('b'), isTrue, reason: 'other peers are separate');
      now = now.add(const Duration(seconds: 61));
      expect(r.allow('a'), isTrue);
    });
    test('five wrong PINs lock for five minutes; right PIN clears', () {
      var now = DateTime(2026, 12, 17, 10);
      final g = PinGuard(clock: () => now);
      for (var i = 0; i < 4; i++) {
        expect(g.check('p', '123456', '000000'), isFalse);
      }
      expect(g.check('p', '123456', '123456'), isTrue, reason: 'cleared after success');
      for (var i = 0; i < 5; i++) {
        g.check('p', '123456', '999999');
      }
      expect(g.locked('p'), isTrue);
      expect(g.check('p', '123456', '123456'), isFalse, reason: 'locked even with the right PIN');
      now = now.add(const Duration(minutes: 5, seconds: 1));
      expect(g.check('p', '123456', '123456'), isTrue);
    });
    test('20 wrong PINs from changing addresses stop all pairing for 10 minutes', () {
      var now = DateTime(2026, 12, 18, 10);
      final g = PinGuard(clock: () => now);
      for (var i = 0; i < 20; i++) {
        g.check('10.0.0.$i', '123456', '000000');
      }
      expect(g.globallyLocked, isTrue);
      expect(g.check('10.0.0.99', '123456', '123456'), isFalse, reason: 'a fresh address too');
      now = now.add(const Duration(minutes: 10, seconds: 1));
      expect(g.check('10.0.0.99', '123456', '123456'), isTrue);
    });
  });
}

class _Fixed implements Random {
  _Fixed(this.v);
  final int v;
  @override
  int nextInt(int max) => v;
  @override
  bool nextBool() => false;
  @override
  double nextDouble() => 0;
}
