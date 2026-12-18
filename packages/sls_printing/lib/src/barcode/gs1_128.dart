import 'package:sls_core/sls_core.dart';

/// GS1-128 (Code 128 with FNC1 in the first position) at the codeword
/// level: the bars, the ZPL `^BC` field data and the TSPL `128M` data all
/// come from one codeword list, so they are the same symbol.
///
/// Code 128 values (ISO/IEC 15417, as tabulated in the TSPL/TSPL2
/// Programming Manual p.62 and Zebra's ZPL `^BC` "Code 128 Invocation
/// Characters"): 99 Code C, 100 Code B (from C), 102 FNC1, 104 Start B,
/// 105 Start C, 106 stop. Length: GS1 General Specifications R26.0 §2.6.10
/// "GS1-128 symbols SHALL NOT be used for symbols that require more than
/// 48 data characters" (counted here with the separators).
abstract final class Gs1128 {
  static const fnc1 = 102, codeB = 100, codeC = 99, startB = 104, startC = 105, stop = 106;
  static const maxDataChars = 48;

  /// Bar/space widths in modules of values 0–106 (106 = 13-module stop).
  static final List<String> patterns =
      ('212222 222122 222221 121223 121322 131222 122213 122312 132212 '
              '221213 221312 231212 112232 122132 122231 113222 123122 123221 '
              '223211 221132 221231 213212 223112 312131 311222 321122 321221 '
              '312212 322112 322211 212123 212321 232121 111323 131123 131321 '
              '112313 132113 132311 211313 231113 231311 112133 112331 132131 '
              '113123 113321 133121 313121 211331 231131 213113 213311 213131 '
              '311123 311321 331121 312113 312311 332111 314111 221411 431111 '
              '111224 111422 121124 121421 141122 141221 112214 112412 122114 '
              '122411 142112 142211 241211 221114 413111 241112 134111 111242 '
              '121142 121241 114212 124112 124211 411212 421112 421211 212141 '
              '214121 412121 111143 111341 131141 114113 114311 411113 411311 '
              '113141 114131 311141 411131 211412 211214 211232 2331112')
          .split(' ');

  /// Codewords: start, data (with FNC1s), check character, stop.
  /// Throws [Gs1Exception] for invalid data or `too_long`.
  static List<int> codewords(String bracketed) {
    final msg = Gs1Message.parseBracketed(bracketed);
    final segs = msg.segments;
    final chars = segs.fold(0, (a, s) => a + s.length) + segs.length - 1;
    if (chars > maxDataChars) throw Gs1Exception('too_long');
    // Tokens: -1 = FNC1, else an ASCII code.
    final tokens = <int>[
      for (var i = 0; i < segs.length; i++) ...[-1, ...segs[i].codeUnits],
    ];
    bool digit(int i) => i < tokens.length && tokens[i] >= 48 && tokens[i] <= 57;
    int run(int i) {
      var n = 0;
      while (digit(i + n)) {
        n++;
      }
      return n;
    }

    final out = <int>[startC];
    var c = true;
    var i = 0;
    while (i < tokens.length) {
      final t = tokens[i];
      if (t == -1) {
        out.add(fnc1);
        i++;
        continue;
      }
      final r = run(i);
      if (c) {
        if (r >= 2) {
          out.add((t - 48) * 10 + tokens[i + 1] - 48);
          i += 2;
          continue;
        }
        out.add(codeB);
        c = false;
      } else if (r >= 4 && r.isEven) {
        out.add(codeC);
        c = true;
        continue;
      }
      out.add(t - 32);
      i++;
    }
    var sum = out[0];
    for (var k = 1; k < out.length; k++) {
      sum += k * out[k];
    }
    return [...out, sum % 103, stop];
  }

  /// Module runs (bar first) of [codewords].
  static List<int> runs(List<int> codewords) => [
    for (final cw in codewords)
      for (final ch in patterns[cw].codeUnits) ch - 48,
  ];

  /// Data part (start … last data codeword) walked with its subset:
  /// yields (value, inC).
  static Iterable<(int, bool)> _data(List<int> cws) sync* {
    var c = cws.first == startC;
    for (var k = 1; k < cws.length - 2; k++) {
      final v = cws[k];
      yield (v, c);
      if (v == codeB && c) c = false;
      if (v == codeC && !c) c = true;
    }
  }

  /// ZPL `^BC` field data with invocation codes (`>;` Start C, `>:` Start
  /// B, `>8` FNC1, `>6` Code B in subset C, `>5` Code C in subset B), as in
  /// Zebra's "Creating GS1 Barcodes via ZPL Script" (`>;>8011234…`). Null
  /// when the data holds `>` (its escape is not verified here).
  static String? zplData(List<int> cws) {
    final b = StringBuffer(cws.first == startC ? '>;' : '>:');
    for (final (v, c) in _data(cws)) {
      if (v == fnc1) {
        b.write('>8');
      } else if (c && v == codeB) {
        b.write('>6');
      } else if (!c && v == codeC) {
        b.write('>5');
      } else if (c) {
        b.write(v.toString().padLeft(2, '0'));
      } else {
        if (v + 32 == 0x3E) return null;
        b.writeCharCode(v + 32);
      }
    }
    return b.toString();
  }

  /// TSPL `128M` data: `!NNN` control codes (TSPL/TSPL2 manual p.62–64,
  /// example `"!105!10201123456789012312112345"`). Null when the data
  /// holds `!` or `"` (their escapes are not verified here).
  static String? tsplData(List<int> cws) {
    final b = StringBuffer('!${cws.first}');
    for (final (v, c) in _data(cws)) {
      if (v == fnc1 || (c && v == codeB) || (!c && v == codeC)) {
        b.write('!${v.toString().padLeft(3, '0')}');
      } else if (c) {
        b.write(v.toString().padLeft(2, '0'));
      } else {
        final ch = v + 32;
        if (ch == 0x21 || ch == 0x22) return null;
        b.writeCharCode(ch);
      }
    }
    return b.toString();
  }
}
