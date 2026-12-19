import 'dart:math';

import 'pin_hash.dart';
import 'roles.dart';
import 'team_user.dart';

export 'team_user.dart';

/// Refused team change (Arabic reason in the app).
class TeamException implements Exception {
  const TeamException(this.code);
  final String code; // forbidden | last_admin | bad_pin | name | unknown
  @override
  String toString() => 'TeamException($code)';
}

/// The local users with their PIN hashes, lockout state and the hash of the
/// one-time admin recovery code. Pure state + rules; the app saves [toJson]
/// in its settings table (never synced, never exported in a sync bundle).
class TeamDirectory {
  TeamDirectory({
    List<TeamUser> users = const [],
    this.recovery,
    this.recoveryLock,
    DateTime Function()? clock,
    this.crypto = const PinCrypto(),
    Random? random,
  }) : _users = [...users],
       _now = clock ?? DateTime.now,
       _random = random ?? Random.secure();

  static const maxFailures = 5;
  static const baseLock = Duration(minutes: 5);
  static const maxLock = Duration(hours: 1);

  final List<TeamUser> _users;
  PinHash? recovery;

  /// Recovery-code guessing uses the same lockout as a user (kept as a
  /// pseudo user record without a PIN).
  TeamUser? recoveryLock;
  final DateTime Function() _now;
  final PinCrypto crypto;
  final Random _random;

  List<TeamUser> get users => List.unmodifiable(_users);
  TeamUser? user(String id) => _users.where((u) => u.id == id).firstOrNull;
  int get adminCount => _users.where((u) => u.role == Role.admin).length;

  /// First admin; returns the recovery code to show **once**.
  Future<String> setup(String adminName, String adminPin) async {
    if (_users.isNotEmpty) throw const TeamException('forbidden');
    _users.add(await _newUser(adminName, Role.admin, adminPin));
    return _issueRecovery();
  }

  Future<TeamUser> addUser(TeamUser by, String name, Role role, String pin) async {
    _require(by, Permission.users);
    final u = await _newUser(name, role, pin);
    _users.add(u);
    return u;
  }

  Future<LoginResult> login(String id, String pin) async {
    final u = user(id);
    if (u == null) return const LoginResult(LoginStatus.unknownUser);
    final (result, next) = await _attempt(u, () => crypto.verify(u.pin, pin));
    _put(next);
    return result.status == LoginStatus.ok ? LoginResult(LoginStatus.ok, user: next) : result;
  }

  Future<void> changePin(TeamUser by, String id, String newPin) async {
    if (by.id != id) _require(by, Permission.users);
    final u = _get(id);
    _put(u.copyWith(pin: await _hashPin(newPin), failures: 0, locks: 0, lockedUntil: () => null));
  }

  void setRole(TeamUser by, String id, Role role) {
    _require(by, Permission.users);
    final u = _get(id);
    if (u.role == Role.admin && role != Role.admin && adminCount == 1) {
      throw const TeamException('last_admin');
    }
    _put(u.copyWith(role: role));
  }

  void rename(TeamUser by, String id, String name) {
    _require(by, Permission.users);
    _put(_get(id).copyWith(name: _name(name)));
  }

  void remove(TeamUser by, String id) {
    _require(by, Permission.users);
    final u = _get(id);
    if (u.role == Role.admin && adminCount == 1) throw const TeamException('last_admin');
    _users.removeWhere((x) => x.id == id);
  }

  /// A new recovery code (the old one stops working). Admins only.
  Future<String> renewRecovery(TeamUser by) {
    _require(by, Permission.users);
    return _issueRecovery();
  }

  /// Forgotten admin PIN: a correct recovery code sets [newPin] on the first
  /// admin, unlocks them and returns a **new** code (each code works once).
  /// Wrong codes lock like wrong PINs.
  Future<({LoginResult result, String? newCode})> recover(String code, String newPin) async {
    final h = recovery;
    final admin = _users.where((u) => u.role == Role.admin).firstOrNull;
    if (h == null || admin == null) {
      return (result: const LoginResult(LoginStatus.unknownUser), newCode: null);
    }
    if (checkNewPin(newPin) != null) throw const TeamException('bad_pin');
    final lock = recoveryLock ?? TeamUser(id: '_recovery', name: '', role: Role.admin, pin: h);
    final (result, next) = await _attempt(
      lock,
      () => crypto.verify(h, normalizeRecoveryCode(code)),
    );
    recoveryLock = next;
    if (result.status != LoginStatus.ok) return (result: result, newCode: null);
    final fixed = admin.copyWith(
      pin: await _hashPin(newPin),
      failures: 0,
      locks: 0,
      lockedUntil: () => null,
    );
    _put(fixed);
    return (result: LoginResult(LoginStatus.ok, user: fixed), newCode: await _issueRecovery());
  }

  Map<String, Object?> toJson() => {
    'v': 1,
    'users': [for (final u in _users) u.toJson()],
    'recovery': recovery?.toJson(),
    'recoveryLock': recoveryLock?.toJson(),
  };

  static TeamDirectory fromJson(
    Map<String, Object?> j, {
    DateTime Function()? clock,
    PinCrypto crypto = const PinCrypto(),
    Random? random,
  }) => TeamDirectory(
    users: [
      for (final u in (j['users'] as List? ?? const [])) TeamUser.fromJson((u as Map).cast()),
    ],
    recovery: j['recovery'] == null ? null : PinHash.fromJson((j['recovery']! as Map).cast()),
    recoveryLock: j['recoveryLock'] == null
        ? null
        : TeamUser.fromJson((j['recoveryLock']! as Map).cast()),
    clock: clock,
    crypto: crypto,
    random: random,
  );

  // ---------------------------------------------------------------------

  Future<(LoginResult, TeamUser)> _attempt(TeamUser u, Future<bool> Function() check) async {
    final now = _now();
    final until = u.lockedUntil;
    if (until != null && now.isBefore(until)) {
      return (LoginResult(LoginStatus.locked, lockedUntil: until), u);
    }
    if (await check()) {
      return (
        const LoginResult(LoginStatus.ok),
        u.copyWith(failures: 0, locks: 0, lockedUntil: () => null),
      );
    }
    final f = u.failures + 1;
    if (f < maxFailures) {
      return (
        LoginResult(LoginStatus.wrongPin, attemptsLeft: maxFailures - f),
        u.copyWith(failures: f, lockedUntil: () => null),
      );
    }
    final ms = min(baseLock.inMilliseconds * (1 << min(u.locks, 10)), maxLock.inMilliseconds);
    final t = now.add(Duration(milliseconds: ms));
    return (
      LoginResult(LoginStatus.locked, lockedUntil: t),
      u.copyWith(failures: 0, locks: u.locks + 1, lockedUntil: () => t),
    );
  }

  Future<String> _issueRecovery() async {
    final code = newRecoveryCode(_random);
    recovery = await crypto.hash(normalizeRecoveryCode(code));
    recoveryLock = null;
    return code;
  }

  Future<TeamUser> _newUser(String name, Role role, String pin) async {
    final n = _name(name);
    if (_users.any((u) => u.name == n)) throw const TeamException('name');
    final id =
        'u${_now().microsecondsSinceEpoch.toRadixString(36)}${_random.nextInt(1 << 20).toRadixString(36)}';
    return TeamUser(id: id, name: n, role: role, pin: await _hashPin(pin));
  }

  Future<PinHash> _hashPin(String pin) {
    if (checkNewPin(pin) != null) throw const TeamException('bad_pin');
    return crypto.hash(pin);
  }

  static String _name(String name) {
    final n = name.trim();
    if (n.isEmpty || n.length > 40) throw const TeamException('name');
    return n;
  }

  /// Checks the actor's role as saved here, not the copy the caller holds.
  void _require(TeamUser by, Permission p) {
    final role = user(by.id)?.role;
    if (role == null || !Permissions.can(role, p)) throw const TeamException('forbidden');
  }

  TeamUser _get(String id) => user(id) ?? (throw const TeamException('unknown'));
  void _put(TeamUser u) {
    final i = _users.indexWhere((x) => x.id == u.id);
    if (i >= 0) _users[i] = u;
  }
}
