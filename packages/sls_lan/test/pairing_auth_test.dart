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

  group('tokens', () {
    test('issue, look up, revoke', () {
      final s = TokenStore(random: Random(1));
      final a = s.issue('هاتف أحمد'), b = s.issue('هاتف سارة');
      expect(a, isNot(b));
      expect(a.length, greaterThanOrEqualTo(43));
      expect(s.deviceFor(a), 'هاتف أحمد');
      expect(s.deviceFor(b), 'هاتف سارة');
      expect(s.deviceFor('nope'), isNull);
      expect(s.deviceFor(null), isNull);
      s.revokeAll();
      expect(s.deviceFor(a), isNull);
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
