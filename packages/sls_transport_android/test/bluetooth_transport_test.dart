import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:sls_printing/sls_printing.dart';
import 'package:sls_transport_android/sls_transport_android.dart';

/// Fake Kotlin side of the `bt*` methods.
class FakeBt {
  final calls = <MethodCall>[];
  bool granted = true;
  final writeErrors = <PlatformException>[];
  final written = <int>[];

  Future<Object?> handle(MethodCall call) async {
    calls.add(call);
    final a = call.arguments as Map<Object?, Object?>?;
    switch (call.method) {
      case 'btState':
        return {'supported': true, 'enabled': true, 'connectGranted': granted, 'scanGranted': false};
      case 'btRequestPermissions':
        return granted;
      case 'btPaired':
        return [
          {'address': 'DC:0D:51:5F:43:3E', 'name': 'MTP-II', 'type': 'classic', 'majorClass': 0x0600, 'bonded': true},
          {'address': 'AA:BB:CC:DD:EE:FF', 'name': null, 'type': 'le', 'bonded': true},
        ];
      case 'btDiscover':
        return [
          {'address': '00:11:22:33:44:55', 'name': 'InnerPrinter', 'type': 'dual'},
        ];
      case 'btConnect':
        return true;
      case 'btWrite':
        if (writeErrors.isNotEmpty) throw writeErrors.removeAt(0);
        final b = a!['bytes']! as Uint8List;
        written.addAll(b);
        return b.length;
      case 'btClose':
        return null;
    }
    return null;
  }
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  const channel = MethodChannel('sls_transport_android');
  late FakeBt bt;

  setUp(() {
    bt = FakeBt();
    TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
        .setMockMethodCallHandler(channel, bt.handle);
  });

  List<String> methods() => bt.calls.map((c) => c.method).toList();

  test('state and paired devices, BLE-only marked', () async {
    final s = await bluetoothState();
    expect((s.supported, s.enabled, s.connectGranted, s.scanGranted), (true, true, true, false));
    final list = await listPairedBluetooth();
    expect(methods(), ['btState', 'btRequestPermissions', 'btPaired']);
    expect(bt.calls[1].arguments, {'scan': false});
    expect(list.first.label, 'MTP-II');
    expect(list.first.majorClass, BluetoothPrinterDevice.majorImaging);
    expect(list.first.bleOnly, isFalse);
    expect(list.last.bleOnly, isTrue);
    expect(list.last.label, 'AA:BB:CC:DD:EE:FF');
  });

  test('discovery asks for the scan permission and passes the timeout', () async {
    final list = await discoverBluetooth(timeout: const Duration(seconds: 5));
    expect(bt.calls.first.arguments, {'scan': true});
    expect(bt.calls.last.arguments, {'timeoutMs': 5000});
    expect(list.single.type, BluetoothDeviceType.dual);
  });

  test('permission denied becomes TransportException', () async {
    bt.granted = false;
    expect(listPairedBluetooth(), throwsA(isA<TransportException>()));
    expect(discoverBluetooth(), throwsA(isA<TransportException>()));
    final t = AndroidBluetoothTransport('DC:0D:51:5F:43:3E');
    await expectLater(t.open(), throwsA(isA<TransportException>()));
    expect(methods().where((m) => m == 'btConnect'), isEmpty);
  });

  test('sendAll connects, writes in chunks and closes', () async {
    final t = AndroidBluetoothTransport('DC:0D:51:5F:43:3E', chunkSize: 128);
    expect(t.describe, 'bt://DC:0D:51:5F:43:3E');
    final n = await sendAll(t, Uint8List.fromList(List.filled(1000, 0x41)));
    expect(n, 1000);
    expect(methods(), ['btRequestPermissions', 'btConnect', 'btWrite', 'btClose']);
    final w = bt.calls[2].arguments as Map;
    expect((w['chunk'], w['chunkDelayMs'], w['timeoutMs']), (128, 10, 10000));
    expect(bt.calls[1].arguments, {'address': 'DC:0D:51:5F:43:3E', 'timeoutMs': 10000});
  });

  test('stale connection with nothing sent is reconnected once', () async {
    bt.writeErrors.add(PlatformException(code: 'not_connected', message: 'x', details: 0));
    final n = await sendAll(AndroidBluetoothTransport('DC:0D:51:5F:43:3E'), Uint8List.fromList([1, 2, 3]));
    expect(n, 3);
    expect(methods(), ['btRequestPermissions', 'btConnect', 'btWrite', 'btConnect', 'btWrite', 'btClose']);
    expect(bt.written, [1, 2, 3]);
  });

  test('a write that failed midway is not resent', () async {
    bt.writeErrors.add(PlatformException(code: 'write_failed', message: 'broken pipe after 512 bytes', details: 512));
    final t = AndroidBluetoothTransport('DC:0D:51:5F:43:3E');
    await expectLater(
      sendAll(t, Uint8List(2000)),
      throwsA(
        isA<TransportException>()
            .having((e) => e.message, 'message', contains('write_failed'))
            .having((e) => e.bytesSent, 'bytesSent (for the print queue)', 512),
      ),
    );
    expect(methods().where((m) => m == 'btWrite').length, 1);
    expect(methods().last, 'btClose');
  });

  test('a second failure after reconnect is reported', () async {
    bt.writeErrors
      ..add(PlatformException(code: 'write_failed', message: 'a', details: 0))
      ..add(PlatformException(code: 'write_failed', message: 'b', details: 0));
    await expectLater(
      sendAll(AndroidBluetoothTransport('DC:0D:51:5F:43:3E'), Uint8List(4)),
      throwsA(isA<TransportException>()),
    );
    expect(methods().where((m) => m == 'btConnect').length, 2);
  });
}
