import 'dart:async';
import 'dart:convert';
import 'dart:io';
import 'dart:typed_data';

import 'auth.dart';
import 'pairing.dart';
import 'protocol.dart';
import 'trust.dart';

/// What the app provides to the host: its printers and a way to print.
abstract class LanHostDelegate {
  Future<List<LanPrinter>> printers();

  /// Prints [job]; throws on failure (the message goes back to the phone
  /// and into the job log).
  Future<void> print(LanJob job);
}

/// Library/template/settings sync with a trusted device (ADR 0018). The
/// records are the JSON of `sls_team`'s `SyncRecord`; the delegate merges
/// [records] from [device] and returns what the device lacks.
abstract class LanSyncDelegate {
  Future<List<Map<String, Object?>>> exchange(String device, List<Map<String, Object?>> records);
}

/// The «مضيف طباعة» server. Off until [start]. Endpoints (JSON):
///
/// - `GET  /v1/info` → `{app, protocol, name}` (no token)
/// - `POST /v1/pair` `{pin, device}` → `{deviceId, secret, name}`
/// - `GET  /v1/printers` (signed) → `{printers: [...]}`
/// - `POST /v1/jobs` (signed) [LanJob] → `{status: "done"}`
/// - `POST /v1/sync` (signed) `{records}` → `{records}` when [sync] is set
///   (the PC allowed sync), else 403 `sync_off`. Same protocol version 2.
///
/// Signed = the [LanAuthHeader] headers with an HMAC of the request made
/// with the device secret ([signRequest]); the secret is sent once, in the
/// pairing answer. Peers outside private ranges get 403; each peer may make
/// [requestsPerMinute] requests; 5 wrong PINs lock a peer for 5 minutes and
/// 20 from anyone stop pairing for 10 minutes ([PinGuard]).
class LanHost {
  LanHost({
    required this.delegate,
    required this.name,
    String? pin,
    this.requestsPerMinute = 60,
    PinGuard? pinGuard,
    DeviceRegistry? registry,
    DateTime Function()? clock,
    this.sync,
  }) : pin = pin ?? generatePin(),
       _clock = clock ?? DateTime.now,
       _guard = pinGuard ?? PinGuard(clock: clock),
       registry = registry ?? DeviceRegistry(clock: clock),
       _limiter = RateLimiter(
         max: requestsPerMinute,
         window: const Duration(minutes: 1),
         clock: clock,
       );

  final LanHostDelegate delegate;

  /// Sync from trusted devices; `null` = not allowed (default).
  LanSyncDelegate? sync;

  /// Shown to the phone after pairing (the PC name).
  final String name;
  final int requestsPerMinute;
  String pin;
  final DateTime Function() _clock;
  final PinGuard _guard;

  /// Trusted phones; survives restarts when the app saves and loads it.
  final DeviceRegistry registry;
  late final RequestVerifier _verifier = RequestVerifier(registry, clock: _clock);
  final RateLimiter _limiter;
  HttpServer? _server;

  final _log = <LanJobRecord>[];
  final _changes = StreamController<void>.broadcast();

  /// Newest first, at most 50.
  List<LanJobRecord> get log => List.unmodifiable(_log);

  /// Fires after a pairing or a job.
  Stream<void> get changes => _changes.stream;
  int get pairedDevices => registry.count;
  bool get pairingLocked => _guard.globallyLocked;
  bool get running => _server != null;
  int? get port => _server?.port;

  /// Binds all IPv4 interfaces on [port] (0 = any free port, for tests).
  Future<void> start({int port = lanDefaultPort, InternetAddress? address}) async {
    if (_server != null) return;
    final s = await HttpServer.bind(address ?? InternetAddress.anyIPv4, port);
    _server = s;
    s.listen((r) => unawaited(_handle(r)));
  }

  Future<void> stop() async {
    await _server?.close(force: true);
    _server = null;
  }

  /// A new PIN for the next pairing. Trusted phones stay trusted; revoke
  /// them in [registry].
  void newPin() {
    pin = generatePin();
    _changes.add(null);
  }

  /// Ends trust in one phone (or every phone with `null`).
  void revoke([String? deviceId]) {
    deviceId == null ? registry.revokeAll() : registry.revoke(deviceId);
    _changes.add(null);
  }

  Future<void> dispose() async {
    await stop();
    await _changes.close();
  }

  Future<void> _handle(HttpRequest req) async {
    final peer = req.connectionInfo?.remoteAddress;
    final res = req.response;
    try {
      if (peer == null || !isLanAddress(peer)) {
        return await _send(res, 403, {'error': LanError.forbidden});
      }
      if (!_limiter.allow(peer.address)) {
        return await _send(res, 429, {'error': LanError.rateLimited});
      }
      final route = '${req.method} ${req.uri.path}';
      switch (route) {
        case 'GET /v1/info':
          return await _send(res, 200, {
            'app': 'sls',
            'protocol': lanProtocolVersion,
            'name': name,
          });
        case 'POST /v1/pair':
          return await _pair(req, peer.address);
        case 'GET /v1/printers':
          if (_device(req, const []) == null) {
            return await _send(res, 401, {'error': _authError(req)});
          }
          final list = await delegate.printers();
          return await _send(res, 200, {
            'printers': [for (final p in list) p.toJson()],
          });
        case 'POST /v1/jobs':
          return await _job(req);
        case 'POST /v1/sync':
          return await _sync(req);
        default:
          return await _send(res, 404, {'error': LanError.notFound});
      }
    } on LanException catch (e) {
      final status = e.code == LanError.tooLarge ? 413 : 400;
      return await _send(res, status, {'error': e.code, 'detail': e.detail});
    } on Object catch (e) {
      return await _send(res, 500, {'error': LanError.printFailed, 'detail': '$e'});
    }
  }

  Future<void> _pair(HttpRequest req, String peer) async {
    if (_guard.locked(peer)) return _send(req.response, 429, {'error': LanError.locked});
    final body = _decode(await _body(req));
    final given = body is Map ? body['pin'] : null;
    final device = body is Map && body['device'] is String ? body['device'] as String : 'هاتف';
    if (given is! String || !_guard.check(peer, pin, given)) {
      final code = _guard.locked(peer) ? LanError.locked : LanError.badPin;
      return _send(req.response, code == LanError.locked ? 429 : 401, {'error': code});
    }
    final (d, secret) = registry.issue(device.length > 40 ? device.substring(0, 40) : device);
    _changes.add(null);
    return _send(req.response, 200, {'deviceId': d.id, 'secret': secret, 'name': name});
  }

  Future<void> _job(HttpRequest req) async {
    final body = await _body(req);
    final id = _device(req, body);
    if (id == null) return _send(req.response, 401, {'error': _authError(req)});
    final device = registry.device(id)?.name ?? id;
    final job = LanJob.fromJson(_decode(body));
    final printers = await delegate.printers();
    final printer = printers.where((p) => p.id == job.printerId).firstOrNull;
    if (printer == null) {
      return _send(req.response, 404, {'error': LanError.unknownPrinter});
    }
    String? error;
    try {
      await delegate.print(job);
    } on Object catch (e) {
      error = '$e';
    }
    record(
      LanJobRecord(
        at: _clock(),
        device: device,
        printerName: printer.name,
        name: job.name,
        copies: job.copies,
        error: error,
      ),
    );
    if (error != null) {
      return _send(req.response, 500, {'error': LanError.printFailed, 'detail': error});
    }
    return _send(req.response, 200, {'status': 'done'});
  }

  Future<void> _sync(HttpRequest req) async {
    final body = await _body(req);
    final id = _device(req, body);
    if (id == null) return _send(req.response, 401, {'error': _authError(req)});
    final s = sync;
    if (s == null) return _send(req.response, 403, {'error': LanError.syncOff});
    final j = _decode(body);
    final recs = j is Map ? j['records'] : null;
    if (recs is! List || recs.any((r) => r is! Map)) {
      throw const LanException(LanError.badJob, 'records');
    }
    final device = registry.device(id)?.name ?? id;
    final List<Map<String, Object?>> back;
    try {
      back = await s.exchange(device, [for (final r in recs) (r as Map).cast<String, Object?>()]);
    } on Object catch (e) {
      return _send(req.response, 500, {'error': LanError.syncFailed, 'detail': '$e'});
    }
    _changes.add(null);
    return _send(req.response, 200, {'records': back});
  }

  /// Adds a line to the job log (newest first, at most 50).
  void record(LanJobRecord r) {
    _log.insert(0, r);
    if (_log.length > 50) _log.removeLast();
    _changes.add(null);
  }

  /// The trusted device id of a correctly signed request, else `null`.
  String? _device(HttpRequest req, List<int> body) {
    String? h(String n) => req.headers.value(n);
    return _verifier.verify(
      method: req.method,
      path: req.uri.path,
      device: h(LanAuthHeader.device),
      time: h(LanAuthHeader.time),
      nonce: h(LanAuthHeader.nonce),
      signature: h(LanAuthHeader.signature),
      body: body,
    );
  }

  /// A v0.4.0 phone still sends a bearer token: tell it to update.
  static String _authError(HttpRequest req) =>
      req.headers.value(HttpHeaders.authorizationHeader)?.startsWith('Bearer ') ?? false
      ? LanError.oldClient
      : LanError.unauthorized;

  static Object? _decode(List<int> bytes) {
    try {
      return jsonDecode(utf8.decode(bytes));
    } on FormatException {
      throw const LanException(LanError.badJob, 'json');
    }
  }

  static Future<List<int>> _body(HttpRequest req) async {
    final len = req.contentLength;
    if (len > lanMaxBodyBytes) throw const LanException(LanError.tooLarge);
    final bytes = BytesBuilder(copy: false);
    await for (final chunk in req) {
      bytes.add(chunk);
      if (bytes.length > lanMaxBodyBytes) throw const LanException(LanError.tooLarge);
    }
    return bytes.takeBytes();
  }

  static Future<void> _send(HttpResponse res, int status, Map<String, Object?> body) async {
    res.statusCode = status;
    res.headers.contentType = ContentType.json;
    res.write(jsonEncode(body));
    await res.close();
  }
}
