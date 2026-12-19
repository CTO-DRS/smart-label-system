import 'dart:io';

import 'package:sls_lan/sls_lan.dart';
import 'package:test/test.dart';

import 'protocol_host_test.dart' show FakeDelegate;

class FakeSync implements LanSyncDelegate {
  final got = <(String, List<Map<String, Object?>>)>[];
  bool fail = false;
  @override
  Future<List<Map<String, Object?>>> exchange(
    String device,
    List<Map<String, Object?>> records,
  ) async {
    if (fail) throw StateError('disk full');
    got.add((device, records));
    return [
      {'kind': 'design', 'id': 'd9', 'v': 3},
    ];
  }
}

Matcher _code(String c) => isA<LanException>().having((e) => e.code, 'code', c);

void main() {
  late LanHost host;
  setUp(() async {
    host = LanHost(delegate: FakeDelegate(), name: 'حاسوب المحل', pin: '042113');
    await host.start(port: 0, address: InternetAddress.loopbackIPv4);
  });
  tearDown(() => host.dispose());

  test('sync needs a trusted device and the PC switch', () async {
    final c = LanClient('127.0.0.1', host.port!);
    await expectLater(c.sync(const []), throwsA(_code(LanError.unauthorized)));
    await c.pair('042113', device: 'هاتف المستودع');
    await expectLater(c.sync(const []), throwsA(_code(LanError.syncOff)));
    final s = FakeSync();
    host.sync = s;
    final back = await c.sync([
      {'kind': 'product', 'id': 'p1', 'v': 1},
    ]);
    expect(back.single['id'], 'd9');
    expect(s.got.single.$1, 'هاتف المستودع');
    expect(s.got.single.$2.single['id'], 'p1');
    s.fail = true;
    await expectLater(c.sync(const []), throwsA(_code(LanError.syncFailed)));
    host.revoke();
    await expectLater(c.sync(const []), throwsA(_code(LanError.unauthorized)));
    c.close();
  });
}
