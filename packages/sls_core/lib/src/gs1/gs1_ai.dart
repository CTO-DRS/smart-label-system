import 'package:meta/meta.dart';

/// What the value of an AI holds (decides validation and the editor hint).
enum Gs1Content { gtin, text, date, decimal, price }

/// One GS1 Application Identifier this app understands.
///
/// Source: the GS1 AI list, https://ref.gs1.org/ai/ and its dataset
/// https://ref.gs1.org/ai/GS1_Application_Identifiers.jsonld (fields
/// `formatString`, `separatorRequired`, `regex`), read 2026-12-18, and the
/// GS1 General Specifications Release 26.0 (Jan 2026) §3.2 / §3.4.
@immutable
class Gs1Ai {
  const Gs1Ai(
    this.ai,
    this.titleAr,
    this.title,
    this.content, {
    required this.minLength,
    required this.maxLength,
    required this.numeric,
    required this.separatorRequired,
  });

  /// "01", "10", "3103", "3922" …
  final String ai;
  final String titleAr;

  /// GS1 data title, e.g. `USE BY or EXPIRY`.
  final String title;
  final Gs1Content content;
  final int minLength, maxLength;

  /// Digits only (N); otherwise GS1 AI encodable character set 82 (X).
  final bool numeric;

  /// GS1 `separatorRequired`: a variable-length field that must end with
  /// FNC1 (or GS) when another element string follows it.
  final bool separatorRequired;

  bool get fixedLength => minLength == maxLength;

  /// Implied decimal places for `310n`/`392n` (the last AI digit).
  int get decimals => ai.length == 4 ? ai.codeUnitAt(3) - 48 : 0;
}

/// The AIs supported in 0.5.0 (formats from the dataset above):
/// 01 N2+N14, 10 N2+X..20 (FNC1), 11/13/15/17 N2+N6, 21 N2+X..20 (FNC1),
/// 310n N4+N6, 392n N4+N..15 (FNC1).
abstract final class Gs1Ais {
  static const gtin = Gs1Ai(
    '01',
    'رقم المنتج GTIN',
    'GTIN',
    Gs1Content.gtin,
    minLength: 14,
    maxLength: 14,
    numeric: true,
    separatorRequired: false,
  );
  static const batch = Gs1Ai(
    '10',
    'رقم التشغيلة',
    'BATCH/LOT',
    Gs1Content.text,
    minLength: 1,
    maxLength: 20,
    numeric: false,
    separatorRequired: true,
  );
  static const prodDate = Gs1Ai('11', 'تاريخ الإنتاج', 'PROD DATE', Gs1Content.date,
      minLength: 6, maxLength: 6, numeric: true, separatorRequired: false);
  static const packDate = Gs1Ai('13', 'تاريخ التعبئة', 'PACK DATE', Gs1Content.date,
      minLength: 6, maxLength: 6, numeric: true, separatorRequired: false);
  static const bestBefore = Gs1Ai('15', 'يُفضّل قبل', 'BEST BEFORE or BEST BY', Gs1Content.date,
      minLength: 6, maxLength: 6, numeric: true, separatorRequired: false);
  static const expiry = Gs1Ai('17', 'تاريخ الانتهاء', 'USE BY or EXPIRY', Gs1Content.date,
      minLength: 6, maxLength: 6, numeric: true, separatorRequired: false);
  static const serial = Gs1Ai(
    '21',
    'الرقم التسلسلي',
    'SERIAL',
    Gs1Content.text,
    minLength: 1,
    maxLength: 20,
    numeric: false,
    separatorRequired: true,
  );

  /// 3100–3105 NET WEIGHT (kg), N4+N6.
  static Gs1Ai netWeightKg(int decimals) => Gs1Ai(
    '310$decimals',
    'الوزن الصافي (كجم)',
    'NET WEIGHT (kg)',
    Gs1Content.decimal,
    minLength: 6,
    maxLength: 6,
    numeric: true,
    separatorRequired: false,
  );

  /// 3920–3929 PRICE (single monetary area), N4+N..15, FNC1 required.
  static Gs1Ai price(int decimals) => Gs1Ai(
    '392$decimals',
    'السعر',
    'PRICE',
    Gs1Content.price,
    minLength: 1,
    maxLength: 15,
    numeric: true,
    separatorRequired: true,
  );

  static const List<Gs1Ai> fixed = [gtin, batch, prodDate, packDate, bestBefore, expiry, serial];

  /// The AI at the start of [s] (2 or 4 digits), or null.
  static Gs1Ai? match(String s) {
    if (s.length >= 2) {
      final two = s.substring(0, 2);
      for (final a in fixed) {
        if (a.ai == two) return a;
      }
    }
    if (s.length >= 4) {
      final d = s.codeUnitAt(3) - 48;
      if (s.startsWith('310') && d >= 0 && d <= 5) return netWeightKg(d);
      if (s.startsWith('392') && d >= 0 && d <= 9) return price(d);
    }
    return null;
  }

  /// Exact lookup by AI string.
  static Gs1Ai? byAi(String ai) {
    final a = match(ai);
    return a != null && a.ai == ai ? a : null;
  }
}

/// GS1 AI encodable character set 82 (GenSpecs §7.11, Figure 7.11-1):
/// `! " % & ' ( ) * + , - . / 0-9 : ; < = > ? A-Z _ a-z`. Same as the
/// dataset regex class `[!%-?A-Z_a-z\x22]`.
bool isGs1Cset82(int c) =>
    c == 0x21 ||
    c == 0x22 ||
    (c >= 0x25 && c <= 0x3F) ||
    (c >= 0x41 && c <= 0x5A) ||
    c == 0x5F ||
    (c >= 0x61 && c <= 0x7A);
