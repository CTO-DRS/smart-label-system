import 'dart:async';
import 'dart:convert';
import 'dart:io';

import 'dart:math';

import 'protocol.dart';
import 'trust.dart';

/// Talks to a [LanHost] on the same network ("اطبع عبر الحاسوب").
class LanClient {
  LanClient(this.host, this.port, {this.deviceId, this.secret, HttpClient? http, Random? random})
    : _http = http ?? (HttpClient()..connectionTimeout = const Duration(seconds: 5)),
      _random = random ?? Random.secure();

  final String host;
  final int port;
  final HttpClient _http;
  final Random _random;

  /// Set by [pair]; may also be restored from an earlier pairing (the
  /// secret from the OS key store).
  String? deviceId, secret;

  /// The PC name given back by [pair] or [info].
  String? hostName;

  Future<void> info() async {
    final j = await _call('GET', '/v1/info');
    if (j['app'] != 'sls') throw const LanException(LanError.notFound, 'not a Smart Label host');
    hostName = j['name'] as String?;
  }

  /// Exchanges the PIN for a trusted-device id and secret.
  Future<({String deviceId, String secret})> pair(String pin, {String device = 'هاتف'}) async {
    final j = await _call('POST', '/v1/pair', body: {'pin': pin, 'device': device});
    final id = j['deviceId'], s = j['secret'];
    if (id is! String || s is! String) throw const LanException(LanError.unauthorized);
    hostName = j['name'] as String? ?? hostName;
    deviceId = id;
    secret = s;
    return (deviceId: id, secret: s);
  }

  Future<List<LanPrinter>> printers() async {
    final j = await _call('GET', '/v1/printers');
    final list = j['printers'];
    if (list is! List) throw const LanException(LanError.badJob, 'printers');
    return [for (final p in list) LanPrinter.fromJson((p as Map).cast<String, Object?>())];
  }

  Future<void> send(LanJob job) async {
    await _call('POST', '/v1/jobs', body: job.toJson(), timeout: const Duration(seconds: 90));
  }

  /// Sends this device's sync records; returns the records the PC has that
  /// this device lacks (`sls_team` `SyncRecord` JSON).
  Future<List<Map<String, Object?>>> sync(List<Map<String, Object?>> records) async {
    final j = await _call(
      'POST',
      '/v1/sync',
      body: {'records': records},
      timeout: const Duration(seconds: 60),
    );
    final list = j['records'];
    if (list is! List) throw const LanException('bad_response');
    return [for (final r in list) (r as Map).cast<String, Object?>()];
  }

  void close() => _http.close(force: true);

  Future<Map<String, Object?>> _call(
    String method,
    String path, {
    Map<String, Object?>? body,
    Duration timeout = const Duration(seconds: 10),
  }) async {
    try {
      final req = await _http.open(method, host, port, path).timeout(timeout);
      final bytes = body == null ? const <int>[] : utf8.encode(jsonEncode(body));
      final id = deviceId, s = secret;
      if (id != null && s != null && path != '/v1/pair') {
        final t = DateTime.now().millisecondsSinceEpoch;
        final nonce = randomToken(_random, 12);
        req.headers
          ..set(LanAuthHeader.device, id)
          ..set(LanAuthHeader.time, '$t')
          ..set(LanAuthHeader.nonce, nonce)
          ..set(
            LanAuthHeader.signature,
            signRequest(
              secret: s,
              method: method,
              path: path,
              timeMs: t,
              nonce: nonce,
              body: bytes,
            ),
          );
      }
      if (body != null) {
        req.headers.contentType = ContentType.json;
        req.add(bytes);
      }
      final res = await req.close().timeout(timeout);
      final text = await res.transform(utf8.decoder).join().timeout(timeout);
      final Object? j = text.isEmpty ? <String, Object?>{} : jsonDecode(text);
      final map = j is Map ? j.cast<String, Object?>() : <String, Object?>{};
      if (res.statusCode != 200) {
        throw LanException(
          map['error'] as String? ?? 'http_${res.statusCode}',
          map['detail'] as String?,
        );
      }
      return map;
    } on LanException {
      rethrow;
    } on TimeoutException {
      throw const LanException('timeout');
    } on SocketException catch (e) {
      throw LanException('unreachable', e.message);
    } on FormatException {
      throw const LanException('bad_response');
    }
  }
}
