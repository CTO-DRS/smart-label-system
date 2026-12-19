import 'dart:convert';
import 'dart:math';
import 'dart:typed_data';

import 'package:crypto/crypto.dart';
import 'package:meta/meta.dart';

/// PBKDF2-HMAC-SHA256 (RFC 8018 §5.2) on `package:crypto`'s HMAC.
/// Checked against the RFC 7914 §11 test vectors.
Uint8List pbkdf2Sha256(List<int> password, List<int> salt, int iterations, int length) {
  if (iterations < 1) throw RangeError.value(iterations, 'iterations');
  if (length < 1) throw RangeError.value(length, 'length');
  final hmac = Hmac(sha256, password);
  final out = Uint8List(length);
  var offset = 0;
  for (var block = 1; offset < length; block++) {
    final first = [
      ...salt,
      block >> 24 & 0xff,
      block >> 16 & 0xff,
      block >> 8 & 0xff,
      block & 0xff,
    ];
    var u = hmac.convert(first).bytes;
    final t = Uint8List.fromList(u);
    for (var i = 1; i < iterations; i++) {
      u = hmac.convert(u).bytes;
      for (var k = 0; k < t.length; k++) {
        t[k] ^= u[k];
      }
    }
    final n = min(t.length, length - offset);
    out.setRange(offset, offset + n, t);
    offset += n;
  }
  return out;
}

/// Byte-by-byte comparison whose time does not depend on where the inputs
/// differ.
bool constantTimeEquals(List<int> a, List<int> b) {
  var diff = a.length ^ b.length;
  for (var i = 0; i < min(a.length, b.length); i++) {
    diff |= a[i] ^ b[i];
  }
  return diff == 0;
}

/// A salted PIN (or recovery code) hash. Only this is stored, never the PIN.
@immutable
class PinHash {
  const PinHash({required this.salt, required this.hash, required this.iterations});

  /// Default work factor. A PIN has few possible values, so the hash only
  /// slows an attacker who copied the database; the lockout guards the app.
  static const defaultIterations = 100000;

  final String salt; // base64, 16 bytes
  final String hash; // base64, 32 bytes
  final int iterations;

  static PinHash create(String secret, {int iterations = defaultIterations, Random? random}) {
    final r = random ?? Random.secure();
    final salt = Uint8List.fromList(List.generate(16, (_) => r.nextInt(256)));
    final h = pbkdf2Sha256(utf8.encode(secret), salt, iterations, 32);
    return PinHash(salt: base64Encode(salt), hash: base64Encode(h), iterations: iterations);
  }

  bool verify(String secret) {
    final h = pbkdf2Sha256(utf8.encode(secret), base64Decode(salt), iterations, 32);
    return constantTimeEquals(h, base64Decode(hash));
  }

  Map<String, Object?> toJson() => {
    'alg': 'pbkdf2-sha256',
    'salt': salt,
    'hash': hash,
    'it': iterations,
  };

  static PinHash fromJson(Map<String, Object?> j) {
    if (j['alg'] != 'pbkdf2-sha256') throw FormatException('alg ${j['alg']}');
    return PinHash(
      salt: j['salt']! as String,
      hash: j['hash']! as String,
      iterations: (j['it']! as num).toInt(),
    );
  }
}

/// Why a new PIN is refused (shown in Arabic by the app).
enum PinProblem { length, digitsOnly, trivial }

/// 4 to 8 digits; not all the same digit and not a straight run
/// (1234, 9876…).
PinProblem? checkNewPin(String pin) {
  if (pin.length < 4 || pin.length > 8) return PinProblem.length;
  if (!RegExp(r'^[0-9]+$').hasMatch(pin)) return PinProblem.digitsOnly;
  final d = pin.codeUnits.map((c) => c - 48).toList();
  bool run(int step) =>
      [for (var i = 1; i < d.length; i++) d[i] - d[i - 1]].every((x) => x == step);
  if (run(0) || run(1) || run(-1)) return PinProblem.trivial;
  return null;
}

/// Crockford base32 letters (no I, L, O, U): easy to read and type.
const _codeAlphabet = '0123456789ABCDEFGHJKMNPQRSTVWXYZ';

/// A one-time admin recovery code: 16 characters (80 random bits) in four
/// groups, e.g. `7KQ2-M9XD-…`.
String newRecoveryCode([Random? random]) {
  final r = random ?? Random.secure();
  final c = List.generate(16, (_) => _codeAlphabet[r.nextInt(32)]).join();
  return [for (var i = 0; i < 16; i += 4) c.substring(i, i + 4)].join('-');
}

/// Upper case without spaces or dashes; O→0, I/L→1 as Crockford reads them.
String normalizeRecoveryCode(String code) => code
    .toUpperCase()
    .replaceAll(RegExp(r'[\s-]'), '')
    .replaceAll('O', '0')
    .replaceAll(RegExp('[IL]'), '1');
