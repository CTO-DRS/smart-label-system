import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:sls_printing/sls_printing.dart';
import 'package:sls_transport_android/sls_transport_android.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  const channel = MethodChannel('sls_transport_android');
  final calls = <MethodCall>[];
  var granted = true;
  String? failWith;

  setUp(() {
    calls.clear();
    granted = true;
    failWith = null;
    TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger.setMockMethodCallHandler(
      channel,
      (call) async {
        calls.add(call);
        switch (call.method) {
          case 'list':
            return [
              {
                'device': '/dev/bus/usb/001/002',
                'vendorId': 0x0A5F,
                'productId': 0x000A,
                'productName': null,
                'printerClass': true,
                'hasPermission': false,
              },
            ];
          case 'requestPermission':
            return granted;
          case 'write':
            if (failWith != null) throw PlatformException(code: failWith!, message: 'x');
            return (call.arguments['bytes'] as Uint8List).length;
        }
        return null;
      },
    );
  });

  test('lists Zebra/printer-class devices', () async {
    final list = await listUsbPrinters();
    expect(list.single.isZebra, isTrue);
    expect(list.single.printerClass, isTrue);
    expect(list.single.label, 'Zebra a5f:a');
  });

  test('open requests permission, write sends bytes over the channel', () async {
    final t = AndroidUsbTransport('/dev/bus/usb/001/002');
    expect(t.describe, 'usb:///dev/bus/usb/001/002');
    final n = await sendAll(t, Uint8List.fromList([0x0A, 0x4E, 0x0A]));
    expect(n, 3);
    expect(calls.map((c) => c.method), ['requestPermission', 'write']);
    expect(calls.last.arguments['timeoutMs'], 10000);
  });

  test('permission denied and native errors become TransportException', () async {
    granted = false;
    await expectLater(AndroidUsbTransport('d').open(), throwsA(isA<TransportException>()));
    failWith = 'write_failed';
    await expectLater(
      AndroidUsbTransport('d').write(Uint8List(1)),
      throwsA(isA<TransportException>()),
    );
  });
}
