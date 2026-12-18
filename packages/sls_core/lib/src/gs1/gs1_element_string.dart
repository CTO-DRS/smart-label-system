import 'package:meta/meta.dart';

import '../validation/barcode_rules.dart';
import 'gs1_ai.dart';
import 'gs1_dates.dart';

/// A GS1 error: [code] is `empty`, `syntax`, `ai_unknown`, `length`,
/// `charset`, `check_digit`, `date`, `duplicate`; [ai] is the element it
/// is about, when there is one.
class Gs1Exception implements Exception {
  Gs1Exception(this.code, [this.ai]);
  final String code;
  final String? ai;
  @override
  String toString() => 'Gs1Exception($code${ai == null ? '' : ' in ($ai)'})';
}

@immutable
class Gs1Element {
  const Gs1Element(this.ai, this.value);
  final Gs1Ai ai;
  final String value;

  @override
  bool operator ==(Object other) =>
      other is Gs1Element && other.ai.ai == ai.ai && other.value == value;
  @override
  int get hashCode => Object.hash(ai.ai, value);
  @override
  String toString() => '(${ai.ai})$value';
}

/// An ordered list of GS1 element strings.
///
/// Concatenation (GS1 General Specifications R26.0 §7.8.3, §7.8.4,
/// §7.8.6): element strings of predefined length (Table 7-6) take no
/// separator; any other "SHALL be terminated by a separator character,
/// unless it is the last element string" (FNC1 in GS1-128 and GS1
/// DataMatrix, always transmitted as GS 0x1D). `separatorRequired` in the
/// AI dataset carries the same rule per AI.
@immutable
class Gs1Message {
  Gs1Message(List<Gs1Element> elements) : elements = List.unmodifiable(elements);
  final List<Gs1Element> elements;

  /// The ASCII group separator a scanner sends for an FNC1 separator.
  static const gs = '\x1D';

  /// Human readable / storage form: `(01)09501101530003(17)271231(10)AB12`.
  String get bracketed => elements.map((e) => e.toString()).join();

  /// The data between FNC1 characters (the leading FNC1 is implied): a new
  /// segment starts after every variable-length element that is not last.
  List<String> get segments {
    final out = <String>[];
    final cur = StringBuffer();
    for (var i = 0; i < elements.length; i++) {
      final e = elements[i];
      cur.write('${e.ai.ai}${e.value}');
      if (e.ai.separatorRequired && i < elements.length - 1) {
        out.add(cur.toString());
        cur.clear();
      }
    }
    if (cur.isNotEmpty) out.add(cur.toString());
    return out;
  }

  /// What a scanner transmits after the symbology identifier.
  String get transmitted => segments.join(gs);

  /// The value of [ai], or null.
  String? valueOf(String ai) {
    for (final e in elements) {
      if (e.ai.ai == ai) return e.value;
    }
    return null;
  }

  /// Parses `(AI)value(AI)value…`. Validates every element ([today] fixes
  /// the date century window).
  static Gs1Message parseBracketed(String input, {DateTime? today}) {
    final s = input.trim();
    if (s.isEmpty) throw Gs1Exception('empty');
    final re = RegExp(r'\((\d{2,4})\)([^()]*)');
    final out = <Gs1Element>[];
    var pos = 0;
    for (final m in re.allMatches(s)) {
      if (m.start != pos) throw Gs1Exception('syntax');
      final ai = Gs1Ais.byAi(m.group(1)!);
      if (ai == null) throw Gs1Exception('ai_unknown', m.group(1));
      out.add(Gs1Element(ai, m.group(2)!));
      pos = m.end;
    }
    if (pos != s.length || out.isEmpty) throw Gs1Exception('syntax');
    return validated(out, today: today);
  }

  /// Parses scanner output: optional symbology identifier (`]C1`, `]d2`,
  /// `]Q3`, `]e0`), then element strings with GS (0x1D) after
  /// variable-length fields.
  static Gs1Message parseTransmitted(String input, {DateTime? today}) {
    var s = input;
    if (RegExp(r'^\][A-Za-z]\d').hasMatch(s)) s = s.substring(3);
    if (s.startsWith(gs)) s = s.substring(1);
    if (s.isEmpty) throw Gs1Exception('empty');
    final out = <Gs1Element>[];
    var i = 0;
    while (i < s.length) {
      final ai = Gs1Ais.match(s.substring(i));
      if (ai == null) throw Gs1Exception('ai_unknown', s.substring(i, (i + 4).clamp(0, s.length)));
      i += ai.ai.length;
      String v;
      if (ai.fixedLength) {
        if (i + ai.maxLength > s.length) throw Gs1Exception('length', ai.ai);
        v = s.substring(i, i + ai.maxLength);
        i += ai.maxLength;
      } else {
        final end = s.indexOf(gs, i);
        v = s.substring(i, end < 0 ? s.length : end);
        i = end < 0 ? s.length : end + 1;
      }
      if (i < s.length && s[i] == gs) i++; // tolerated after fixed length
      out.add(Gs1Element(ai, v));
    }
    return validated(out, today: today);
  }

  /// Checks every element; returns the message or throws [Gs1Exception].
  static Gs1Message validated(List<Gs1Element> els, {DateTime? today}) {
    if (els.isEmpty) throw Gs1Exception('empty');
    final seen = <String, String>{};
    for (final e in els) {
      final err = gs1ValueError(e.ai, e.value, today: today);
      if (err != null) throw Gs1Exception(err, e.ai.ai);
      final prev = seen[e.ai.ai];
      if (prev != null) throw Gs1Exception('duplicate', e.ai.ai);
      seen[e.ai.ai] = e.value;
    }
    return Gs1Message(els);
  }
}

/// Null when [value] is valid for [ai], else `length`, `charset`,
/// `check_digit` or `date`.
String? gs1ValueError(Gs1Ai ai, String value, {DateTime? today}) {
  if (value.length < ai.minLength || value.length > ai.maxLength) return 'length';
  for (final c in value.codeUnits) {
    if (ai.numeric ? (c < 48 || c > 57) : !isGs1Cset82(c)) return 'charset';
  }
  switch (ai.content) {
    case Gs1Content.gtin:
      final want = gtinCheckDigit(value.substring(0, 13));
      if (value.codeUnitAt(13) - 48 != want) return 'check_digit';
    case Gs1Content.date:
      if (gs1DateToCalendar(value, today: today) == null) return 'date';
    case Gs1Content.text || Gs1Content.decimal || Gs1Content.price:
      break;
  }
  return null;
}

/// Null when [bracketed] is a valid GS1 element string, else the error code
/// (used by `barcodeDataError` for the GS1 symbologies).
String? gs1DataError(String bracketed, {DateTime? today}) {
  try {
    Gs1Message.parseBracketed(bracketed, today: today);
    return null;
  } on Gs1Exception catch (e) {
    return e.code;
  }
}

/// A GTIN-8/12/13/14 (with check digit) padded to the 14 digits of AI (01).
String? gtin14(String gtin) {
  final g = gtin.trim();
  if (!RegExp(r'^(\d{8}|\d{12,14})$').hasMatch(g)) return null;
  final p = g.padLeft(14, '0');
  return gtinCheckDigit(p.substring(0, 13)) == p.codeUnitAt(13) - 48 ? p : null;
}
