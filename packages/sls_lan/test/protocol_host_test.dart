import 'dart:convert';
import 'dart:io';
import 'dart:typed_data';

import 'package:sls_lan/sls_lan.dart';
import 'package:test/test.dart';

LanJob job({String printer = 'p1', int copies = 2, int w = 20, int h = 3}) => LanJob(
  printerId: printer,
  copies: copies,
  dpi: 203,
  widthHmm: 5000,
  heightHmm: 3000,
  widthDots: w,
  heightDots: h,
  bits: Uint8List(LanJob.bytesFor(w, h))..[0] = 0x80,
  name: 'ملصق رف',
);

class FakeDelegate implements LanHostDelegate {
  final jobs = <LanJob>[];
  bool fail = false;
  @override
  Future<List<LanPrinter>> printers() async => const [
    LanPrinter(id: 'p1', name: 'Xprinter XP-365B', dpi: 203, maxWidthDots: 832, isDefault: true),
  ];
  @override
  Future<void> print(LanJob job) async {
    if (fail) throw StateError('paper out');
    jobs.add(job);
  }
}

void main() {
  group('job schema', () {
    test('round trip', () {
      final j = LanJob.fromJson(jsonDecode(jsonEncode(job().toJson())));
      expect(j.printerId, 'p1');
      expect(j.copies, 2);
      expect(j.widthDots, 20);
      expect(j.bits.length, 9);
      expect(j.bits[0], 0x80);
      expect(j.name, 'ملصق رف');
    });

    test('rejects bad fields with the field name', () {
      Map<String, Object?> m() => jsonDecode(jsonEncode(job().toJson())) as Map<String, Object?>;
      void bad(Map<String, Object?> j, String why) => expect(
        () => LanJob.fromJson(j),
        throwsA(isA<LanException>().having((e) => e.detail, 'detail', why)),
      );
      bad(m()..['v'] = 1, 'v');
      bad(m()..['copies'] = 0, 'copies');
      bad(m()..['copies'] = 101, 'copies');
      bad(m()..['printerId'] = '', 'printerId');
      bad(m()..remove('label'), 'label');
      bad(
        m()..['label'] = {...(m()['label'] as Map<String, Object?>), 'widthDots': 5000},
        'widthDots',
      );
      bad(m()..['label'] = {...(m()['label'] as Map<String, Object?>), 'dpi': 50}, 'dpi');
      bad(m()..['label'] = {...(m()['label'] as Map<String, Object?>), 'bits': '!!'}, 'bits');
      bad(
        m()..['label'] = {...(m()['label'] as Map<String, Object?>), 'heightDots': 4},
        'bits_length',
      );
      expect(() => LanJob.fromJson('x'), throwsA(isA<LanException>()));
    });

    test('printer json', () {
      final p = LanPrinter.fromJson(
        const LanPrinter(id: 'a', name: 'b', dpi: 300, maxWidthDots: 1248).toJson(),
      );
      expect([p.id, p.name, p.dpi, p.maxWidthDots, p.isDefault], ['a', 'b', 300, 1248, false]);
    });
  });

  group('host + client over loopback', () {
    late FakeDelegate d;
    late LanHost host;
    LanClient client() => LanClient('127.0.0.1', host.port!);

    setUp(() async {
      d = FakeDelegate();
      host = LanHost(delegate: d, name: 'حاسوب المحل', pin: '042113');
      await host.start(port: 0, address: InternetAddress.loopbackIPv4);
    });
    tearDown(() => host.dispose());

    test('info needs no pairing; printers and jobs need a signed request', () async {
      final c = client();
      await c.info();
      expect(c.hostName, 'حاسوب المحل');
      await expectLater(c.printers(), throwsA(_code(LanError.unauthorized)));
      await expectLater(c.send(job()), throwsA(_code(LanError.unauthorized)));
      c
        ..deviceId = 'forged'
        ..secret = 'forged';
      await expectLater(c.printers(), throwsA(_code(LanError.unauthorized)));
      c.close();
      final old = HttpClient();
      final req = await old.get('127.0.0.1', host.port!, '/v1/printers');
      req.headers.set('authorization', 'Bearer abc');
      final res = await req.close();
      expect(res.statusCode, 401);
      expect(await res.transform(utf8.decoder).join(), contains(LanError.oldClient));
      old.close(force: true);
    });

    test('pair, list printers, print, job log', () async {
      final c = client();
      await expectLater(c.pair('000000'), throwsA(_code(LanError.badPin)));
      await c.pair('042113', device: 'هاتف أحمد');
      expect(host.pairedDevices, 1);
      final printers = await c.printers();
      expect(printers.single.name, 'Xprinter XP-365B');
      await c.send(job(copies: 3));
      expect(d.jobs.single.copies, 3);
      expect(host.log.single.device, 'هاتف أحمد');
      expect(host.log.single.ok, isTrue);
      await expectLater(c.send(job(printer: 'nope')), throwsA(_code(LanError.unknownPrinter)));
      d.fail = true;
      await expectLater(c.send(job()), throwsA(_code(LanError.printFailed)));
      expect(host.log.first.error, contains('paper out'));
      c.close();
    });

    test('trust survives a new PIN and a host restart; revoke ends it', () async {
      final c = client();
      final p = await c.pair('042113', device: 'هاتف أحمد');
      host.newPin();
      expect(await c.printers(), hasLength(1), reason: 'a new PIN only affects new pairings');
      final saved = (host.registry.devices, host.registry.secrets);
      await host.dispose();
      host = LanHost(delegate: d, name: 'حاسوب المحل', pin: '111222')
        ..registry.load(saved.$1, saved.$2);
      await host.start(port: 0, address: InternetAddress.loopbackIPv4);
      final again = LanClient('127.0.0.1', host.port!, deviceId: p.deviceId, secret: p.secret);
      expect(await again.printers(), hasLength(1));
      host.revoke(p.deviceId);
      await expectLater(again.printers(), throwsA(_code(LanError.unauthorized)));
      c.close();
      again.close();
    });

    test('wrong PINs lock the peer', () async {
      final c = client();
      for (var i = 0; i < 5; i++) {
        await expectLater(c.pair('111111'), throwsA(isA<LanException>()));
      }
      await expectLater(c.pair('042113'), throwsA(_code(LanError.locked)));
      c.close();
    });

    test('rate limit per peer', () async {
      await host.stop();
      host = LanHost(delegate: d, name: 'x', pin: '042113', requestsPerMinute: 3);
      await host.start(port: 0, address: InternetAddress.loopbackIPv4);
      final c = client();
      for (var i = 0; i < 3; i++) {
        await c.info();
      }
      await expectLater(c.info(), throwsA(_code(LanError.rateLimited)));
      c.close();
    });

    test('malformed body and unknown route', () async {
      final c = client();
      await c.pair('042113');
      final http = HttpClient();
      final req = await http.post('127.0.0.1', host.port!, '/v1/jobs');
      final body = utf8.encode('{not json');
      final t = DateTime.now().millisecondsSinceEpoch;
      req.headers
        ..set(LanAuthHeader.device, c.deviceId!)
        ..set(LanAuthHeader.time, '$t')
        ..set(LanAuthHeader.nonce, 'nonce-123')
        ..set(
          LanAuthHeader.signature,
          signRequest(
            secret: c.secret!,
            method: 'POST',
            path: '/v1/jobs',
            timeMs: t,
            nonce: 'nonce-123',
            body: body,
          ),
        );
      req.add(body);
      final res = await req.close();
      expect(res.statusCode, 400);
      final r2 = await (await http.get('127.0.0.1', host.port!, '/admin')).close();
      expect(r2.statusCode, 404);
      http.close(force: true);
      c.close();
    });

    test('unreachable host', () async {
      final port = host.port!;
      await host.stop();
      final c = LanClient('127.0.0.1', port);
      await expectLater(c.info(), throwsA(_code('unreachable')));
      c.close();
    });
  });
}

Matcher _code(String code) => isA<LanException>().having((e) => e.code, 'code', code);
