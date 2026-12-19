import 'dart:async';
import 'dart:isolate';

import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:sls_team/sls_team.dart';

import '../../../app/providers.dart';
import '../../../data/repositories/audit_repository.dart';

/// Settings keys (never synced: `team.` is on the sync deny list).
abstract final class TeamKeys {
  static const directory = 'team.directory';
  static const approval = 'team.approval';
}

/// What bootstrap read before the first frame, so the router knows at once
/// whether to ask who is using the app. Tests leave it empty (single user).
@immutable
class InitialTeam {
  const InitialTeam({this.directory, this.approval});
  final Object? directory, approval;
}

final initialTeamProvider = Provider<InitialTeam>((ref) => const InitialTeam());

/// PBKDF2 off the UI thread. Tests override it with a cheap one.
final pinCryptoProvider = Provider<PinCrypto>(
  (ref) => PinCrypto(
    hashFn: (s, it) => Isolate.run(() => PinHash.create(s, iterations: it)),
    verifyFn: (h, s) => Isolate.run(() => h.verify(s)),
  ),
);

@immutable
class TeamState {
  const TeamState({this.directory, this.current, this.policy = ApprovalPolicy.off});

  /// `null` = roles off (single-user mode, everything allowed).
  final TeamDirectory? directory;

  /// Who is using the app now; `null` with roles on = locked (switch user).
  final TeamUser? current;
  final ApprovalPolicy policy;

  bool get on => directory != null && directory!.users.isNotEmpty;
  bool get locked => on && current == null;

  /// The role the permission checks use (`null` = single user).
  Role? get role => on ? (current?.role ?? Role.operator) : null;
  bool can(Permission p) => !locked && Permissions.can(role, p);

  List<TeamUser> get users => directory?.users ?? const [];
  List<TeamUser> get approvers => [
    for (final u in users)
      if (ApprovalPolicy.canApprove(u.role)) u,
  ];
}

/// Owns the users, the signed-in user and the approval policy.
class TeamController extends Notifier<TeamState> {
  @override
  TeamState build() {
    final init = ref.read(initialTeamProvider);
    final d = init.directory;
    final dir = d is Map
        ? TeamDirectory.fromJson(d.cast<String, Object?>(), crypto: ref.read(pinCryptoProvider))
        : null;
    final s = TeamState(
      directory: dir != null && dir.users.isNotEmpty ? dir : null,
      policy: ApprovalPolicy.fromJson(init.approval),
    );
    _actor(s);
    return s;
  }

  Future<void> _save(TeamState s) async {
    state = s;
    _actor(s);
    final repo = ref.read(settingsRepositoryProvider);
    await repo.write(TeamKeys.directory, s.directory?.toJson());
    await repo.write(TeamKeys.approval, s.policy.toJson());
  }

  static void _actor(TeamState s) =>
      AuditActor.current = !s.on ? AuditActor.single : (s.current?.name ?? AuditActor.single);

  AuditRepository get _audit => ref.read(auditRepositoryProvider);

  /// Turns roles on with the first admin; returns the recovery code to show
  /// once. The admin stays signed in.
  Future<String> enable(String adminName, String adminPin) async {
    final dir = TeamDirectory(crypto: ref.read(pinCryptoProvider));
    final code = await dir.setup(adminName, adminPin);
    await _save(TeamState(directory: dir, current: dir.users.single, policy: state.policy));
    await _audit.append('team.enable', 'user', dir.users.single.id);
    return code;
  }

  /// Back to single-user mode: users and PIN hashes are deleted. Admins only.
  Future<void> disable() async {
    if (!state.can(Permission.users)) throw const TeamException('forbidden');
    await _audit.append('team.disable', 'user', state.current?.id);
    await _save(const TeamState());
  }

  Future<LoginResult> signIn(String userId, String pin) async {
    final dir = state.directory;
    if (dir == null) return const LoginResult(LoginStatus.unknownUser);
    final r = await dir.login(userId, pin);
    await _save(
      TeamState(directory: dir, current: r.ok ? r.user : state.current, policy: state.policy),
    );
    await _audit.append(r.ok ? 'team.sign_in' : 'team.sign_in.failed', 'user', userId, {
      if (!r.ok) 'status': r.status.name,
    });
    return r;
  }

  /// Checks an approver's PIN without changing who is signed in.
  Future<LoginResult> verifyApprover(String userId, String pin) async {
    final dir = state.directory;
    final u = dir?.user(userId);
    if (dir == null || u == null || !ApprovalPolicy.canApprove(u.role)) {
      return const LoginResult(LoginStatus.unknownUser);
    }
    final r = await dir.login(userId, pin);
    await _save(TeamState(directory: dir, current: state.current, policy: state.policy));
    return r;
  }

  /// Locks the app until someone signs in.
  Future<void> signOut() async {
    if (!state.on) return;
    await _audit.append('team.sign_out', 'user', state.current?.id);
    state = TeamState(directory: state.directory, policy: state.policy);
    _actor(state);
  }

  Future<T> _edit<T>(Future<T> Function(TeamDirectory d, TeamUser by) f, String action) async {
    final dir = state.directory, by = state.current;
    if (dir == null || by == null) throw const TeamException('forbidden');
    final out = await f(dir, by);
    await _save(TeamState(directory: dir, current: dir.user(by.id) ?? by, policy: state.policy));
    await _audit.append(action, 'user', by.id);
    return out;
  }

  Future<TeamUser> addUser(String name, Role role, String pin) =>
      _edit((d, by) => d.addUser(by, name, role, pin), 'team.user_add');
  Future<void> setRole(String id, Role role) =>
      _edit((d, by) async => d.setRole(by, id, role), 'team.role');
  Future<void> removeUser(String id) =>
      _edit((d, by) async => d.remove(by, id), 'team.user_remove');
  Future<void> changePin(String id, String pin) =>
      _edit((d, by) => d.changePin(by, id, pin), 'team.pin_change');
  Future<String> renewRecovery() => _edit((d, by) => d.renewRecovery(by), 'team.recovery_renew');

  /// Forgotten admin PIN (see [TeamDirectory.recover]).
  Future<({LoginResult result, String? newCode})> recover(String code, String newPin) async {
    final dir = state.directory;
    if (dir == null) return (result: const LoginResult(LoginStatus.unknownUser), newCode: null);
    final r = await dir.recover(code, newPin);
    await _save(
      TeamState(directory: dir, current: r.result.ok ? r.result.user : null, policy: state.policy),
    );
    await _audit.append(r.result.ok ? 'team.recovered' : 'team.recover.failed', 'user', null);
    return r;
  }

  Future<void> setPolicy(ApprovalPolicy p) async {
    if (!state.can(Permission.settings)) throw const TeamException('forbidden');
    await _save(TeamState(directory: state.directory, current: state.current, policy: p));
    await _audit.append('team.approval_policy', 'settings', null, p.toJson());
  }
}

final teamProvider = NotifierProvider<TeamController, TeamState>(TeamController.new);
