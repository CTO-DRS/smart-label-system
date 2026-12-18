import 'dart:async';
import 'dart:convert';
import 'dart:ffi' show Abi;
import 'dart:io';

import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:sls_integration/sls_integration.dart';
import 'package:url_launcher/url_launcher.dart';

import '../../app/providers.dart';
import '../../app/version.dart';
import '../../data/repositories/settings_repository.dart';

/// Which download fits this install (per-ABI APK or the Windows Setup).
UpdateTarget currentUpdateTarget() {
  if (Platform.isWindows) return UpdateTarget.windows;
  return switch (Abi.current()) {
    Abi.androidArm64 => UpdateTarget.androidArm64,
    Abi.androidArm => UpdateTarget.androidArm32,
    Abi.androidX64 => UpdateTarget.androidX64,
    _ => UpdateTarget.other,
  };
}

/// Plain `dart:io` GET with a 10 s limit (tests override it).
final updateHttpProvider = Provider<HttpGet>(
  (ref) => (uri, headers) async {
    final c = HttpClient()..connectionTimeout = const Duration(seconds: 10);
    try {
      final req = await c.getUrl(uri).timeout(const Duration(seconds: 10));
      headers.forEach(req.headers.set);
      final res = await req.close().timeout(const Duration(seconds: 10));
      final body = await res.transform(utf8.decoder).join().timeout(const Duration(seconds: 10));
      return (res.statusCode, body);
    } finally {
      c.close(force: true);
    }
  },
);

final updateCheckerProvider = Provider<UpdateChecker>(
  (ref) => UpdateChecker(
    current: AppVersion.tryParse(appVersion)!,
    target: currentUpdateTarget(),
    get: ref.watch(updateHttpProvider),
  ),
);

final updateClockProvider = Provider<DateTime Function()>((ref) => DateTime.now);

/// Opens a link in the browser (tests override it). Never installs anything.
final urlOpenerProvider = Provider<Future<bool> Function(Uri uri)>(
  (ref) =>
      (uri) => launchUrl(uri, mode: LaunchMode.externalApplication),
);

@immutable
class UpdateState {
  const UpdateState({
    this.loaded = false,
    this.enabled = false,
    this.checking = false,
    this.lastAttempt,
    this.result,
  });
  final bool loaded, enabled, checking;
  final DateTime? lastAttempt;
  final UpdateResult? result;

  UpdateState copy({bool? enabled, bool? checking, DateTime? lastAttempt, UpdateResult? result}) =>
      UpdateState(
        loaded: true,
        enabled: enabled ?? this.enabled,
        checking: checking ?? this.checking,
        lastAttempt: lastAttempt ?? this.lastAttempt,
        result: result ?? this.result,
      );
}

/// Off by default. When on, checks at launch at most once a day; «تحقق الآن»
/// checks on request. Results stay on screen; nothing is downloaded or
/// installed by the app.
class UpdateController extends Notifier<UpdateState> {
  static const enabledKey = 'update.check_enabled';
  static const lastKey = 'update.last_attempt';

  @override
  UpdateState build() {
    unawaited(_load());
    return const UpdateState();
  }

  SettingsRepository get _repo => ref.read(settingsRepositoryProvider);
  DateTime _now() => ref.read(updateClockProvider)();

  Future<void> _load() async {
    final on = await _repo.readBool(enabledKey) ?? false;
    final raw = await _repo.readString(lastKey);
    final last = raw == null ? null : DateTime.tryParse(raw);
    state = UpdateState(loaded: true, enabled: on, lastAttempt: last);
    if (on && ref.read(updateCheckerProvider).due(_now(), last)) await check();
  }

  Future<void> setEnabled(bool on) async {
    await _repo.write(enabledKey, on);
    state = state.copy(enabled: on);
    if (on && ref.read(updateCheckerProvider).due(_now(), state.lastAttempt)) await check();
  }

  Future<void> check() async {
    if (state.checking) return;
    final at = _now();
    state = state.copy(checking: true, lastAttempt: at);
    await _repo.write(lastKey, at.toUtc().toIso8601String());
    final r = await ref.read(updateCheckerProvider).check();
    state = state.copy(checking: false, result: r);
  }
}

final updateControllerProvider = NotifierProvider<UpdateController, UpdateState>(
  UpdateController.new,
);
