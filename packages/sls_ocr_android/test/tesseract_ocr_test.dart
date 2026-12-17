import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:sls_assistant/sls_assistant.dart';
import 'package:sls_ocr_android/sls_ocr_android.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  final messenger = TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger;
  final calls = <MethodCall>[];
  tearDown(() {
    calls.clear();
    messenger.setMockMethodCallHandler(slsOcrChannel, null);
  });

  void fake(Future<Object?> Function(MethodCall c) h) =>
      messenger.setMockMethodCallHandler(slsOcrChannel, (c) {
        calls.add(c);
        return h(c);
      });

  test('passes path, data path and languages; groups lines into blocks', () async {
    fake(
      (c) async => {
        'width': 1200,
        'height': 900,
        'lines': [
          {
            'text': 'تمر سكري',
            'left': 100,
            'top': 50,
            'width': 500,
            'height': 90,
            'confidence': 92.0,
            'block': 0,
          },
          {
            'text': 'فاخر',
            'left': 110,
            'top': 150,
            'width': 200,
            'height': 70,
            'confidence': 61.0,
            'block': 0,
          },
          {
            'text': '25.00 SAR',
            'left': 700,
            'top': 400,
            'width': 300,
            'height': 80,
            'confidence': 95.0,
            'block': 1,
          },
        ],
      },
    );
    final code = OcrCode('6281007031233', OcrCodeFormat.ean13, const OcrRect(0, 600, 400, 200));
    final scan = await const TesseractOcr().recognize('/p.jpg', dataPath: '/d', codes: [code]);
    expect(calls.single.method, 'recognize');
    expect(calls.single.arguments, {
      'path': '/p.jpg',
      'dataPath': '/d',
      'languages': 'ara+eng',
      'maxSide': 2400,
    });
    expect(scan.imageWidth, 1200);
    expect(scan.blocks, hasLength(2));
    expect(scan.blocks.first.text, 'تمر سكري\nفاخر');
    expect(scan.blocks.first.confidence, closeTo(0.61, 1e-9));
    expect(scan.codes.single.value, '6281007031233');
  });

  test('platform errors become TesseractException with the code', () async {
    fake((c) async => throw PlatformException(code: 'no_data', message: 'missing ara.traineddata'));
    await expectLater(
      const TesseractOcr().recognize('/p.jpg', dataPath: '/d'),
      throwsA(isA<TesseractException>().having((e) => e.code, 'code', 'no_data')),
    );
  });

  test('empty result gives an empty scan', () async {
    fake((c) async => {'width': 10, 'height': 10, 'lines': <Object?>[]});
    final scan = await const TesseractOcr().recognize('/p.jpg', dataPath: '/d');
    expect(scan.blocks, isEmpty);
  });
}
