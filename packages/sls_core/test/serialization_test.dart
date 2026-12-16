import 'dart:convert';

import 'package:sls_core/sls_core.dart';
import 'package:test/test.dart';

import 'fixtures.dart';

void main() {
  const codec = DocumentCodec();
  test('round trip preserves every field', () {
    final d = sampleDoc();
    final json = codec.encode(d);
    expect((jsonDecode(json) as Map)['schema'], 'sls.label/v1');
    expect(codec.decode(json), d);
  });
  test('round trip of fully-styled element', () {
    final e = const TextElement(
      ElementCommon(
        id: 'x',
        frame: Frame(x: -5, y: 7, width: 30, height: 40, rotation: 45.5),
        zIndex: 9,
        locked: true,
        visible: false,
        name: 'title',
        style: ElementStyle(
          strokeColor: 0xFF112233,
          fillColor: 0x80FFFFFF,
          strokeWidth: 10,
          fontSizePt: 18.5,
          bold: true,
          italic: true,
          align: TextAlignment.center,
          direction: TextDir.rtl,
          fontFamily: 'Cairo',
        ),
        binding: DataBinding(field: 'name_ar', format: 'trim|upper'),
      ),
      text: 'مرحبا',
      maxLines: 3,
    );
    final back = DocumentCodec.elementFromJson(
      JsonReader(jsonDecode(jsonEncode(DocumentCodec.elementToJson(e)))),
    );
    expect(back, e);
  });
  test('rejects malformed input with path', () {
    expect(() => codec.decode('not json'), throwsFormatException);
    expect(() => codec.decode('[]'), throwsFormatException);
    final m = codec.toJson(sampleDoc());
    m['schema'] = 'sls.label/v99';
    expect(
      () => codec.fromJson(m),
      throwsA(
        isA<FormatException>().having((e) => e.message, 'msg', contains('unsupported schema')),
      ),
    );
    final m2 = jsonDecode(codec.encode(sampleDoc())) as Map<String, Object?>;
    ((m2['elements'] as List)[0] as Map)['frame'] = {'x': 'a', 'y': 0, 'w': 1, 'h': 1};
    expect(
      () => codec.fromJson(m2),
      throwsA(
        isA<FormatException>().having((e) => e.message, 'msg', contains(r'$.elements[0].frame.x')),
      ),
    );
    final m3 = jsonDecode(codec.encode(sampleDoc())) as Map<String, Object?>;
    ((m3['elements'] as List)[0] as Map)['kind'] = 'hologram';
    expect(() => codec.fromJson(m3), throwsFormatException);
    final m4 = jsonDecode(codec.encode(sampleDoc())) as Map<String, Object?>;
    m4.remove('schema');
    expect(() => codec.fromJson(m4), throwsFormatException);
  });
  test('accepts integral doubles but not fractional ints', () {
    final m = jsonDecode(codec.encode(sampleDoc())) as Map<String, Object?>;
    (m['canvas'] as Map)['w'] = 5000.0;
    expect(codec.fromJson(m).canvas.width, 5000);
    (m['canvas'] as Map)['w'] = 5000.5;
    expect(() => codec.fromJson(m), throwsFormatException);
  });
  group('SchemaMigrator', () {
    test('applies steps in order until target', () {
      final migrator = SchemaMigrator(
        target: 'sls.label/v1',
        steps: {
          'sls.label/v0': (j) => j
            ..['schema'] = 'sls.label/v0.5'
            ..['name'] = 'from v0',
          'sls.label/v0.5': (j) => j..['schema'] = 'sls.label/v1',
        },
      );
      final m = codec.toJson(sampleDoc())..['schema'] = 'sls.label/v0';
      final d = DocumentCodec(migrator: migrator).fromJson(m);
      expect(d.name, 'from v0');
    });
    test('detects loops', () {
      final migrator = SchemaMigrator(
        target: 'sls.label/v1',
        steps: {'a': (j) => j..['schema'] = 'b', 'b': (j) => j..['schema'] = 'a'},
      );
      expect(
        () => migrator.migrate({'schema': 'a'}),
        throwsA(isA<FormatException>().having((e) => e.message, 'm', contains('loop'))),
      );
    });
  });
}
