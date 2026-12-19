@Timeout(Duration(minutes: 3))
library;

import 'dart:convert';
import 'dart:math';
import 'dart:typed_data';

import 'package:archive/archive.dart';
import 'package:sls_core/sls_core.dart';
import 'package:test/test.dart';

import 'fixtures.dart';

/// Seeded fuzz tests for the template parsers: `.slabel` packages and the
/// document JSON codec. Only [SlabelIntegrityException] / [FormatException]
/// (shown to the user in Arabic by the app) may escape, quickly.
void main() {
  const seeds = [3, 11, 99, 2026];
  const pkg = SlabelPackage();
  const codec = DocumentCodec();
  final good = pkg.encode(sampleDoc());
  final json = utf8.encode(codec.encode(sampleDoc()));

  void survives(String what, void Function() f) {
    final sw = Stopwatch()..start();
    try {
      f();
    } on SlabelIntegrityException {
      // expected
    } on FormatException {
      // expected (codec)
    } catch (e, st) {
      fail('$what: unexpected ${e.runtimeType}: $e\n$st');
    }
    expect(sw.elapsed, lessThan(const Duration(seconds: 5)), reason: what);
  }

  Uint8List mutate(Random r, List<int> src) {
    final b = Uint8List.fromList(src);
    for (var j = 0; j < 1 + r.nextInt(10); j++) {
      b[r.nextInt(b.length)] = r.nextInt(256);
    }
    return b;
  }

  for (final seed in seeds) {
    test('slabel: random, truncated and bit-flipped (seed $seed)', () {
      final r = Random(seed);
      for (var i = 0; i < 40; i++) {
        final rnd = Uint8List.fromList(List.generate(r.nextInt(3000), (_) => r.nextInt(256)));
        survives('random $i', () => pkg.decode(rnd));
        survives('zip head $i', () => pkg.decode([0x50, 0x4B, 3, 4, ...rnd]));
        survives('flip $i', () => pkg.decode(mutate(r, good)));
        final cut = r.nextInt(good.length);
        survives('cut $cut', () => pkg.decode(good.sublist(0, cut)));
      }
    });

    test('document JSON: mutated text and wrong shapes (seed $seed)', () {
      final r = Random(seed);
      for (var i = 0; i < 60; i++) {
        final b = mutate(r, json);
        survives('flip $i', () => codec.decode(utf8.decode(b, allowMalformed: true)));
        final cut = r.nextInt(json.length);
        survives('cut $i', () => codec.decode(utf8.decode(json.sublist(0, cut), allowMalformed: true)));
      }
    });
  }

  test('document JSON: hostile values', () {
    final base = jsonDecode(utf8.decode(json)) as Map<String, Object?>;
    final bad = <Object?>[null, -1, 1e308, double.nan.toString(), 'x' * 100000, [], {}, true];
    for (final k in base.keys) {
      for (final v in bad) {
        survives('$k=$v', () => codec.decode(jsonEncode({...base, k: v})));
      }
    }
    final el = (base['elements'] as List).first as Map<String, Object?>;
    for (final k in el.keys) {
      for (final v in bad) {
        survives('element.$k', () => codec.decode(jsonEncode({...base, 'elements': [{...el, k: v}]})));
      }
    }
    survives('deep', () => codec.decode('${'[' * 4000}${']' * 4000}'));
    survives('rtl name', () => codec.decode(jsonEncode({...base, 'name': '\u202Eملصق\u202C \u200F'})));
  });

  test('slabel: manifest and entries swapped for junk', () {
    final r = Random(17);
    final a = ZipDecoder().decodeBytes(good);
    for (final f in a.files) {
      for (var i = 0; i < 10; i++) {
        final out = Archive();
        for (final g in a.files) {
          final bytes = g.name == f.name
              ? Uint8List.fromList(List.generate(r.nextInt(400), (_) => r.nextInt(256)))
              : g.readBytes()!;
          out.add(ArchiveFile.bytes(g.name, bytes));
        }
        survives('${f.name} $i', () => pkg.decode(ZipEncoder().encodeBytes(out)));
      }
    }
    survives('bomb', () {
      final out = Archive()..add(ArchiveFile.bytes('document.json', Uint8List(40 * 1024 * 1024)));
      pkg.decode(ZipEncoder().encodeBytes(out));
    });
  });
}
