import 'dart:async';
import 'dart:io';
import 'dart:typed_data';

import 'package:sls_printing/sls_printing.dart';
import 'package:test/test.dart';

void main() {
  test('TCP transport delivers every byte to a 9100-style listener', () async {
    final server = await ServerSocket.bind(InternetAddress.loopbackIPv4, 0);
    final received = Completer<List<int>>();
    server.listen((s) async {
      final data = <int>[];
      await s.forEach(data.addAll);
      received.complete(data);
    });
    final payload = Uint8List.fromList(List.generate(70000, (i) => i & 0xFF));
    final t = TcpTransport('127.0.0.1', port: server.port);
    expect(t.describe, 'tcp://127.0.0.1:${server.port}');
    expect(await sendAll(t, payload), payload.length);
    expect(await received.future.timeout(const Duration(seconds: 5)), payload);
    await server.close();
  });

  test('connection refused is a TransportException', () async {
    final server = await ServerSocket.bind(InternetAddress.loopbackIPv4, 0);
    final port = server.port;
    await server.close();
    final t = TcpTransport('127.0.0.1', port: port, timeout: const Duration(seconds: 2));
    await expectLater(t.open(), throwsA(isA<TransportException>()));
  });

  test('argument checks', () {
    expect(() => TcpTransport(''), throwsArgumentError);
    expect(() => TcpTransport('h', port: 0), throwsRangeError);
  });
}
