import 'dart:async';
import 'dart:convert';
import 'dart:io';

import 'protocol.dart';

/// Talks to a [LanHost] on the same network ("اطبع عبر الحاسوب").
class LanClient {
  LanClient(this.host, this.port, {this.token, HttpClient? http})
    : _http = http ?? (HttpClient()..connectionTimeout = const Duration(seconds: 5));

  final String host;
  final int port;
  final HttpClient _http;

  /// Set by [pair]; may also be restored from an earlier pairing.
  String? token;

  /// The PC name given back by [pair] or [info].
  String? hostName;

  Future<void> info() async {
    final j = await _call('GET', '/v1/info');
    if (j['app'] != 'sls') throw const LanException(LanError.notFound, 'not a Smart Label host');
    hostName = j['name'] as String?;
  }

  /// Exchanges the PIN for a token.
  Future<String> pair(String pin, {String device = 'هاتف'}) async {
    final j = await _call('POST', '/v1/pair', body: {'pin': pin, 'device': device});
    final t = j['token'];
    if (t is! String) throw const LanException(LanError.unauthorized);
    hostName = j['name'] as String? ?? hostName;
    return token = t;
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

  void close() => _http.close(force: true);

  Future<Map<String, Object?>> _call(
    String method,
    String path, {
    Map<String, Object?>? body,
    Duration timeout = const Duration(seconds: 10),
  }) async {
    try {
      final req = await _http.open(method, host, port, path).timeout(timeout);
      if (token != null) req.headers.set(HttpHeaders.authorizationHeader, 'Bearer $token');
      if (body != null) {
        req.headers.contentType = ContentType.json;
        req.add(utf8.encode(jsonEncode(body)));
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
