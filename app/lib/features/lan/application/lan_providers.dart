import 'dart:async';
import 'dart:io';

import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:sls_lan/sls_lan.dart';

import '../../../app/providers.dart';
import '../../../data/repositories/settings_repository.dart';
import '../../../shared/secure/secret_store.dart';
import '../../printing/application/printing_providers.dart';
import '../../printing/application/transport_factory.dart' as tf;
import '../../sync/application/sync_providers.dart';
import 'lan_job_printer.dart';
import 'lan_trust_store.dart';

/// «مضيف طباعة» exists on Windows only (the PC with the printers).
final lanHostSupportedProvider = Provider<bool>((ref) => Platform.isWindows);

/// «اطبع عبر الحاسوب» exists on Android only.
final lanClientSupportedProvider = Provider<bool>((ref) => Platform.isAndroid);

/// Binds the server. Tests override it so no socket is opened.
final lanBindProvider = Provider<Future<void> Function(LanHost host, int port)>(
  (ref) =>
      (host, port) => host.start(port: port),
);

/// This PC's LAN addresses (overridden in tests and screenshots).
final lanAddressesProvider = Provider<Future<List<String>> Function()>((ref) => localLanAddresses);

@immutable
class LanHostState {
  const LanHostState({
    this.loaded = false,
    this.enabled = false,
    this.port = lanDefaultPort,
    this.running = false,
    this.pin = '',
    this.addresses = const [],
    this.log = const [],
    this.paired = 0,
    this.devices = const [],
    this.error,
    this.allowSync = false,
  });
  final bool loaded, enabled, running;

  /// Trusted phones may sync the library, designs and settings (ADR 0018).
  final bool allowSync;
  final int port;
  final String pin;
  final List<String> addresses;
  final List<LanJobRecord> log;
  final int paired;

  /// Phones that may print without a PIN, newest first.
  final List<TrustedDevice> devices;

  /// Why the server did not start (port in use…), shown under the switch.
  final String? error;

  /// The QR payload for the first address, or null when not running.
  String? get payload =>
      running && addresses.isNotEmpty ? PairingPayload(addresses.first, port, pin).encode() : null;
}

/// Owns the [LanHost]: off by default, remembers the switch and port, and
/// starts again at launch when the user left it on.
class LanHostController extends Notifier<LanHostState> {
  LanHost? _host;
  StreamSubscription<void>? _sub;
  final _registry = DeviceRegistry();
  var _allowSync = false;
  Set<String> _savedIds = {};

  LanTrustStore get _trust =>
      LanTrustStore(ref.read(settingsRepositoryProvider), ref.read(secretStoreProvider));

  @override
  LanHostState build() {
    ref.onDispose(() {
      _sub?.cancel();
      unawaited(_host?.dispose());
    });
    if (ref.read(lanHostSupportedProvider)) unawaited(_load());
    return const LanHostState();
  }

  SettingsRepository get _repo => ref.read(settingsRepositoryProvider);

  Future<void> _load() async {
    final on = await _repo.readBool(SettingsRepository.lanHost) ?? false;
    final port = await _repo.read(SettingsRepository.lanPort);
    _allowSync = await _repo.readBool(allowSyncKey) ?? false;
    await _trust.loadInto(_registry);
    _savedIds = {for (final d in _registry.devices) d.id};
    _registry.onChanged = () {
      unawaited(_persist());
      _refresh(force: true);
    };
    state = LanHostState(
      allowSync: _allowSync,
      loaded: true,
      port: port is int ? port : lanDefaultPort,
      devices: _devices,
      paired: _registry.count,
    );
    if (on) await setEnabled(true);
  }

  Future<void> setEnabled(bool on) async {
    await _repo.write(SettingsRepository.lanHost, on);
    if (on) {
      await _start();
    } else {
      await _stop();
      state = LanHostState(
        allowSync: _allowSync,
        loaded: true,
        port: state.port,
        devices: _devices,
        paired: _registry.count,
      );
    }
  }

  List<TrustedDevice> get _devices =>
      _registry.devices.toList()..sort((a, b) => b.pairedAt.compareTo(a.pairedAt));

  Future<void> _persist() async {
    await _trust.save(_registry, _savedIds);
    _savedIds = {for (final d in _registry.devices) d.id};
  }

  /// Ends trust in one phone, or in all of them with `null`; that phone
  /// needs the PIN again.
  Future<void> revoke([String? deviceId]) async {
    deviceId == null ? _registry.revokeAll() : _registry.revoke(deviceId);
    await _persist();
    _refresh(force: true);
  }

  Future<void> setPort(int port) async {
    if (port < 1024 || port > 65535) return;
    await _repo.write(SettingsRepository.lanPort, port);
    final wasOn = state.enabled;
    await _stop();
    state = LanHostState(
      allowSync: _allowSync,
      loaded: true,
      port: port,
      devices: _devices,
      paired: _registry.count,
    );
    if (wasOn) await _start();
  }

  static const allowSyncKey = 'lan.allow_sync';

  /// Lets trusted phones sync (off by default); applies at once.
  Future<void> setAllowSync(bool on) async {
    _allowSync = on;
    await _repo.write(allowSyncKey, on);
    _host?.sync = on ? lanSyncHost(ref) : null;
    _refresh(force: true);
  }

  void newPin() {
    _host?.newPin();
    _refresh();
  }

  Future<void> _start() async {
    await _stop();
    final host = LanHost(
      registry: _registry,
      name: Platform.localHostname,
      sync: _allowSync ? lanSyncHost(ref) : null,
      delegate: LanJobPrinter(
        printersRepo: ref.read(printerRepositoryProvider),
        audit: ref.read(auditRepositoryProvider),
        transportFor: tf.transportFor,
        systemPrinterFor: tf.systemPrinterFor,
      ),
    );
    try {
      await ref.read(lanBindProvider)(host, state.port);
    } on Object catch (e) {
      state = LanHostState(
        allowSync: _allowSync,
        loaded: true,
        enabled: true,
        port: state.port,
        devices: _devices,
        paired: _registry.count,
        error: '$e',
      );
      return;
    }
    _host = host;
    _sub = host.changes.listen((_) => _refresh());
    final addresses = await ref.read(lanAddressesProvider)();
    state = LanHostState(
      allowSync: _allowSync,
      loaded: true,
      enabled: true,
      running: true,
      port: state.port,
      pin: host.pin,
      addresses: addresses,
      devices: _devices,
      paired: _registry.count,
    );
  }

  Future<void> _stop() async {
    await _sub?.cancel();
    _sub = null;
    await _host?.dispose();
    _host = null;
  }

  void _refresh({bool force = false}) {
    final h = _host;
    if (h == null) {
      if (force) {
        state = LanHostState(
          allowSync: _allowSync,
          loaded: true,
          port: state.port,
          devices: _devices,
          paired: _registry.count,
        );
      }
      return;
    }
    state = LanHostState(
      allowSync: _allowSync,
      loaded: true,
      enabled: true,
      running: true,
      port: state.port,
      pin: h.pin,
      addresses: state.addresses,
      log: h.log,
      paired: h.pairedDevices,
      devices: _devices,
    );
  }

  /// For tests: records a job in the log as if a phone had sent it.
  @visibleForTesting
  LanHost? get host => _host;
}

final lanHostControllerProvider = NotifierProvider<LanHostController, LanHostState>(
  LanHostController.new,
);
