import 'package:meta/meta.dart';

import 'pin_hash.dart';
import 'roles.dart';

/// Hashing hooks. The app runs them in an isolate; tests use few iterations.
class PinCrypto {
  const PinCrypto({this.iterations = PinHash.defaultIterations, this.hashFn, this.verifyFn});
  final int iterations;
  final Future<PinHash> Function(String secret, int iterations)? hashFn;
  final Future<bool> Function(PinHash hash, String secret)? verifyFn;

  Future<PinHash> hash(String s) async =>
      hashFn != null ? hashFn!(s, iterations) : PinHash.create(s, iterations: iterations);
  Future<bool> verify(PinHash h, String s) async =>
      verifyFn != null ? verifyFn!(h, s) : h.verify(s);
}

@immutable
class TeamUser {
  const TeamUser({
    required this.id,
    required this.name,
    required this.role,
    required this.pin,
    this.failures = 0,
    this.locks = 0,
    this.lockedUntil,
  });

  final String id;
  final String name;
  final Role role;
  final PinHash pin;

  /// Wrong PINs since the last good one / the last lock.
  final int failures;

  /// Locks in a row (each one twice as long, at most 1 hour).
  final int locks;
  final DateTime? lockedUntil;

  TeamUser copyWith({
    String? name,
    Role? role,
    PinHash? pin,
    int? failures,
    int? locks,
    DateTime? Function()? lockedUntil,
  }) => TeamUser(
    id: id,
    name: name ?? this.name,
    role: role ?? this.role,
    pin: pin ?? this.pin,
    failures: failures ?? this.failures,
    locks: locks ?? this.locks,
    lockedUntil: lockedUntil == null ? this.lockedUntil : lockedUntil(),
  );

  Map<String, Object?> toJson() => {
    'id': id,
    'name': name,
    'role': role.name,
    'pin': pin.toJson(),
    'failures': failures,
    'locks': locks,
    'lockedUntil': lockedUntil?.toUtc().toIso8601String(),
  };

  static TeamUser fromJson(Map<String, Object?> j) => TeamUser(
    id: j['id']! as String,
    name: j['name']! as String,
    role: Role.values.byName(j['role']! as String),
    pin: PinHash.fromJson((j['pin']! as Map).cast()),
    failures: (j['failures'] as num?)?.toInt() ?? 0,
    locks: (j['locks'] as num?)?.toInt() ?? 0,
    lockedUntil: j['lockedUntil'] == null ? null : DateTime.parse(j['lockedUntil']! as String),
  );
}

enum LoginStatus { ok, wrongPin, locked, unknownUser }

@immutable
class LoginResult {
  const LoginResult(this.status, {this.user, this.lockedUntil, this.attemptsLeft = 0});
  final LoginStatus status;
  final TeamUser? user;
  final DateTime? lockedUntil;
  final int attemptsLeft;
  bool get ok => status == LoginStatus.ok;
}
