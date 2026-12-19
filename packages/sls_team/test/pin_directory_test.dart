import 'dart:convert';
import 'dart:math';

import 'package:sls_team/sls_team.dart';
import 'package:test/test.dart';

String hex(List<int> b) => b.map((x) => x.toRadixString(16).padLeft(2, '0')).join();

void main() {
  group('PBKDF2-HMAC-SHA256 (RFC 7914 §11 vectors)', () {
    test('passwd / salt / c=1', () {
      expect(
        hex(pbkdf2Sha256(utf8.encode('passwd'), utf8.encode('salt'), 1, 64)),
        '55ac046e56e3089fec1691c22544b605f94185216dde0465e68b9d57c20dacbc'
        '49ca9cccf179b645991664b39d77ef317c71b845b1e30bd509112041d3a19783',
      );
    });
    test('Password / NaCl / c=80000', () {
      expect(
        hex(pbkdf2Sha256(utf8.encode('Password'), utf8.encode('NaCl'), 80000, 64)),
        '4ddcd8f60b98be21830cee5ef22701f9641a4418d04c0414aeff08876b34ab56'
        'a1d425a1225833549adb841b51c9b3176a272bdebba1d078478f62b397f33c8d',
      );
    });
  });

  test('PinHash is salted, verifies, round-trips and never holds the PIN', () {
    final a = PinHash.create('2580', iterations: 10), b = PinHash.create('2580', iterations: 10);
    expect(a.hash, isNot(b.hash));
    expect(a.verify('2580'), isTrue);
    expect(a.verify('2581'), isFalse);
    final j = jsonEncode(a.toJson());
    expect(j, isNot(contains('2580')));
    expect(PinHash.fromJson((jsonDecode(j) as Map).cast()).verify('2580'), isTrue);
    expect(() => PinHash.fromJson({'alg': 'md5'}), throwsFormatException);
  });

  test('new PIN rules', () {
    expect(checkNewPin('123'), PinProblem.length);
    expect(checkNewPin('123456789'), PinProblem.length);
    expect(checkNewPin('12a4'), PinProblem.digitsOnly);
    for (final p in ['0000', '1234', '9876', '456789']) {
      expect(checkNewPin(p), PinProblem.trivial, reason: p);
    }
    expect(checkNewPin('2580'), isNull);
    expect(checkNewPin('19731'), isNull);
  });

  test('recovery codes: 4 groups of 4 Crockford letters, normalised', () {
    final c = newRecoveryCode(Random(1));
    expect(c, matches(RegExp(r'^[0-9A-HJKMNP-TV-Z]{4}(-[0-9A-HJKMNP-TV-Z]{4}){3}$')));
    expect(normalizeRecoveryCode(' ab-cd o il '), 'ABCD011');
  });

  group('TeamDirectory', () {
    late DateTime now;
    TeamDirectory dir() =>
        TeamDirectory(clock: () => now, crypto: const PinCrypto(iterations: 2), random: Random(7));
    setUp(() => now = DateTime.utc(2026, 12, 19, 10));

    test('setup makes one admin and a recovery code; second setup refused', () async {
      final d = dir();
      final code = await d.setup('أحمد', '2580');
      expect(code.length, 19);
      expect(d.users.single.role, Role.admin);
      expect(() => d.setup('x', '2580'), throwsA(isA<TeamException>()));
    });

    test('login, wrong PIN count, lockout doubles and expires', () async {
      final d = dir();
      await d.setup('admin', '2580');
      final id = d.users.single.id;
      expect((await d.login(id, '2580')).ok, isTrue);
      for (var i = 4; i >= 1; i--) {
        final r = await d.login(id, '0101');
        expect(r.status, LoginStatus.wrongPin);
        expect(r.attemptsLeft, i);
      }
      final locked = await d.login(id, '0101');
      expect(locked.status, LoginStatus.locked);
      expect(locked.lockedUntil, now.add(const Duration(minutes: 5)));
      // Even the right PIN is refused while locked.
      expect((await d.login(id, '2580')).status, LoginStatus.locked);
      now = now.add(const Duration(minutes: 6));
      for (var i = 0; i < 5; i++) {
        await d.login(id, '0101');
      }
      expect(d.user(id)!.lockedUntil, now.add(const Duration(minutes: 10)));
      now = now.add(const Duration(minutes: 11));
      expect((await d.login(id, '2580')).ok, isTrue);
      expect(d.user(id)!.locks, 0);
      expect((await d.login('nobody', '2580')).status, LoginStatus.unknownUser);
    });

    test('only users with the users permission manage; last admin stays', () async {
      final d = dir();
      await d.setup('admin', '2580');
      final admin = d.users.single;
      final sup = await d.addUser(admin, 'مشرف ١', Role.supervisor, '1357');
      final op = await d.addUser(admin, 'مشغّل ١', Role.operator, '2468');
      expect(() => d.addUser(sup, 'x', Role.operator, '1470'), throwsA(isA<TeamException>()));
      expect(() => d.setRole(op, op.id, Role.admin), throwsA(isA<TeamException>()));
      expect(() => d.setRole(admin, admin.id, Role.operator), throwsA(isA<TeamException>()));
      expect(() => d.remove(admin, admin.id), throwsA(isA<TeamException>()));
      expect(
        () => d.addUser(admin, 'مشرف ١', Role.operator, '1470'),
        throwsA(isA<TeamException>()),
      );
      expect(() => d.addUser(admin, 'y', Role.operator, '1111'), throwsA(isA<TeamException>()));
      d.setRole(admin, sup.id, Role.admin);
      d.setRole(admin, admin.id, Role.operator); // another admin exists now
      // A stale copy still saying admin is not trusted.
      expect(() => d.remove(admin, op.id), throwsA(isA<TeamException>()));
      await d.changePin(op, op.id, '3690'); // own PIN
      expect((await d.login(op.id, '3690')).ok, isTrue);
    });

    test('recovery code resets the admin PIN once, wrong codes lock', () async {
      final d = dir();
      final code = await d.setup('admin', '2580');
      final id = d.users.single.id;
      for (var i = 0; i < 5; i++) {
        await d.login(id, '0101'); // admin locked out
      }
      final bad = await d.recover('AAAA-AAAA-AAAA-AAAA', '3691');
      expect(bad.result.status, LoginStatus.wrongPin);
      expect(() => d.recover(code, '1111'), throwsA(isA<TeamException>()));
      final ok = await d.recover(code.toLowerCase().replaceAll('-', ' '), '3691');
      expect(ok.result.ok, isTrue);
      expect(ok.newCode, isNot(code));
      expect((await d.login(id, '3691')).ok, isTrue);
      // The used code no longer works.
      expect((await d.recover(code, '4702')).result.status, LoginStatus.wrongPin);
      for (var i = 0; i < 4; i++) {
        await d.recover(code, '4702');
      }
      expect((await d.recover(ok.newCode!, '4702')).result.status, LoginStatus.locked);
    });

    test('JSON round trip keeps users, hashes and locks, no PIN in clear', () async {
      final d = dir();
      final code = await d.setup('admin', '2580');
      await d.addUser(d.users.single, 'op', Role.operator, '2468');
      final s = jsonEncode(d.toJson());
      expect(s, isNot(contains('2580')));
      expect(s, isNot(contains(code)));
      final e = TeamDirectory.fromJson(
        (jsonDecode(s) as Map).cast(),
        crypto: const PinCrypto(iterations: 2),
      );
      expect(e.users.map((u) => u.name), ['admin', 'op']);
      expect((await e.login(e.users.last.id, '2468')).ok, isTrue);
      expect((await e.recover(code, '3691')).result.ok, isTrue);
    });
  });
}
