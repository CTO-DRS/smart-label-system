import 'dart:async';
import 'dart:io';

import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:sls_lan/sls_lan.dart';

import '../../../app/providers.dart';
import '../../../data/repositories/settings_repository.dart';
import '../../printing/application/printing_providers.dart';
import '../../printing/application/transport_factory.dart' as tf;
import 'lan_job_printer.dart';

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
    this.error,
  });
  final bool loaded, enabled, running;
  final int port;
  final String pin;
  final List<String> addresses;
  final List<LanJobRecord> log;
  final int paired;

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
    state = LanHostState(loaded: true, port: port is int ? port : lanDefaultPort);
    if (on) await setEnabled(true);
  }

  Future<void> setEnabled(bool on) async {
    await _repo.write(SettingsRepository.lanHost, on);
    if (on) {
      await _start();
    } else {
      await _stop();
      state = LanHostState(loaded: true, port: state.port);
    }
  }

  Future<void> setPort(int port) async {
    if (port < 1024 || port > 65535) return;
    await _repo.write(SettingsRepository.lanPort, port);
    final wasOn = state.enabled;
    await _stop();
    state = LanHostState(loaded: true, port: port);
    if (wasOn) await _start();
  }

  void newPin() {
    _host?.newPin();
    _refresh();
  }

  Future<void> _start() async {
    await _stop();
    final host = LanHost(
      name: Platform.localHostname,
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
      state = LanHostState(loaded: true, enabled: true, port: state.port, error: '$e');
      return;
    }
    _host = host;
    _sub = host.changes.listen((_) => _refresh());
    final addresses = await ref.read(lanAddressesProvider)();
    state = LanHostState(
      loaded: true,
      enabled: true,
      running: true,
      port: state.port,
      pin: host.pin,
      addresses: addresses,
    );
  }

  Future<void> _stop() async {
    await _sub?.cancel();
    _sub = null;
    await _host?.dispose();
    _host = null;
  }

  void _refresh() {
    final h = _host;
    if (h == null) return;
    state = LanHostState(
      loaded: true,
      enabled: true,
      running: true,
      port: state.port,
      pin: h.pin,
      addresses: state.addresses,
      log: h.log,
      paired: h.pairedDevices,
    );
  }

  /// For tests: records a job in the log as if a phone had sent it.
  @visibleForTesting
  LanHost? get host => _host;
}

final lanHostControllerProvider = NotifierProvider<LanHostController, LanHostState>(
  LanHostController.new,
);
