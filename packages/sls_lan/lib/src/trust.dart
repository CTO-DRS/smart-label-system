import 'dart:convert';
import 'dart:math';

import 'package:crypto/crypto.dart';
import 'package:meta/meta.dart';

import 'pairing.dart';

/// A phone the PC trusts after a correct PIN. The shared secret is kept
/// apart (OS key store on both sides); this record is safe to show and save.
@immutable
class TrustedDevice {
  const TrustedDevice({
    required this.id,
    required this.name,
    required this.pairedAt,
    this.lastSeen,
  });
  final String id;
  final String name;
  final DateTime pairedAt;
  final DateTime? lastSeen;

  TrustedDevice seen(DateTime at) =>
      TrustedDevice(id: id, name: name, pairedAt: pairedAt, lastSeen: at);

  Map<String, Object?> toJson() => {
    'id': id,
    'name': name,
    'pairedAt': pairedAt.toUtc().toIso8601String(),
    'lastSeen': lastSeen?.toUtc().toIso8601String(),
  };

  static TrustedDevice fromJson(Map<String, Object?> j) => TrustedDevice(
    id: j['id']! as String,
    name: (j['name'] as String?) ?? '',
    pairedAt: DateTime.parse(j['pairedAt']! as String),
    lastSeen: j['lastSeen'] == null ? null : DateTime.parse(j['lastSeen']! as String),
  );
}

/// Random url-safe text of [bytes] random bytes.
String randomToken(Random r, [int bytes = 32]) =>
    base64Url.encode(List<int>.generate(bytes, (_) => r.nextInt(256))).replaceAll('=', '');

/// Trusted devices and their secrets (the host side). Pairing survives
/// restarts and a new PIN; only [revoke] / [revokeAll] end it.
class DeviceRegistry {
  DeviceRegistry({Random? random, DateTime Function()? clock})
    : _random = random ?? Random.secure(),
      _clock = clock ?? DateTime.now;

  final Random _random;
  final DateTime Function() _clock;
  final _devices = <String, TrustedDevice>{};
  final _secrets = <String, String>{};

  /// Called after every change, so the app can save the list and secrets.
  void Function()? onChanged;

  List<TrustedDevice> get devices => List.unmodifiable(_devices.values);
  Map<String, String> get secrets => Map.unmodifiable(_secrets);
  int get count => _devices.length;

  /// Restores saved devices; ones without a secret are dropped.
  void load(List<TrustedDevice> devices, Map<String, String> secrets) {
    _devices.clear();
    _secrets.clear();
    for (final d in devices) {
      final s = secrets[d.id];
      if (s == null) continue;
      _devices[d.id] = d;
      _secrets[d.id] = s;
    }
  }

  /// Trusts a new device; returns it with its 32-byte secret.
  (TrustedDevice, String) issue(String name) {
    final d = TrustedDevice(id: randomToken(_random, 12), name: name, pairedAt: _clock());
    final secret = randomToken(_random);
    _devices[d.id] = d;
    _secrets[d.id] = secret;
    onChanged?.call();
    return (d, secret);
  }

  String? secretFor(String id) => _secrets[id];
  TrustedDevice? device(String id) => _devices[id];

  void touch(String id) {
    final d = _devices[id];
    if (d != null) _devices[id] = d.seen(_clock());
  }

  void revoke(String id) {
    if (_devices.remove(id) != null) {
      _secrets.remove(id);
      onChanged?.call();
    }
  }

  void revokeAll() {
    _devices.clear();
    _secrets.clear();
    onChanged?.call();
  }
}

/// Request headers of the per-request HMAC (protocol 2).
abstract final class LanAuthHeader {
  static const device = 'x-sls-device';
  static const time = 'x-sls-time';
  static const nonce = 'x-sls-nonce';
  static const signature = 'x-sls-signature';
}

/// HMAC-SHA256 over `METHOD\npath\ntime\nnonce\nsha256(body)` with the
/// device secret. The secret itself never crosses the network after pairing,
/// and the signature binds the body, so a changed job is refused.
String signRequest({
  required String secret,
  required String method,
  required String path,
  required int timeMs,
  required String nonce,
  List<int> body = const [],
}) {
  final msg = '$method\n$path\n$timeMs\n$nonce\n${sha256.convert(body)}';
  final mac = Hmac(sha256, utf8.encode(secret)).convert(utf8.encode(msg));
  return base64Url.encode(mac.bytes).replaceAll('=', '');
}

/// Checks signed requests: known device, time within [skew], nonce not seen
/// within [skew] (replay), signature equal in constant time.
class RequestVerifier {
  RequestVerifier(
    this.registry, {
    this.skew = const Duration(minutes: 5),
    DateTime Function()? clock,
  }) : _clock = clock ?? DateTime.now;

  final DeviceRegistry registry;
  final Duration skew;
  final DateTime Function() _clock;
  final _seen = <String, DateTime>{};

  /// The device id when the request is genuine, else `null`.
  String? verify({
    required String method,
    required String path,
    required String? device,
    required String? time,
    required String? nonce,
    required String? signature,
    List<int> body = const [],
  }) {
    if (device == null || time == null || nonce == null || signature == null) return null;
    if (nonce.length < 8 || nonce.length > 64) return null;
    final secret = registry.secretFor(device);
    final ms = int.tryParse(time);
    if (secret == null || ms == null) return null;
    final now = _clock();
    final at = DateTime.fromMillisecondsSinceEpoch(ms, isUtc: true);
    if (now.difference(at).abs() > skew) return null;
    _seen.removeWhere((_, t) => now.difference(t) > skew * 2);
    final key = '$device/$nonce';
    if (_seen.containsKey(key)) return null;
    final want = signRequest(
      secret: secret,
      method: method,
      path: path,
      timeMs: ms,
      nonce: nonce,
      body: body,
    );
    if (!constantTimeEquals(want, signature)) return null;
    _seen[key] = now;
    registry.touch(device);
    return device;
  }
}
