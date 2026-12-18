import 'dart:math';

import 'package:meta/meta.dart';
import 'package:sls_core/sls_core.dart';

/// Result of checking a bar code value typed in the wizard or the editor.
@immutable
class BarcodeCheck {
  const BarcodeCheck(this.reason, {this.fixed});

  /// `null` when valid; otherwise `empty`, `charset`, `length`,
  /// `check_digit` or `too_long` (see `barcodeDataError`).
  final String? reason;

  /// A corrected value when the fix is unambiguous (wrong or missing check
  /// digit); `null` otherwise.
  final String? fixed;

  bool get ok => reason == null;
}

int? _payloadLen(BarcodeSymbology s) => switch (s) {
  BarcodeSymbology.ean13 => 12,
  BarcodeSymbology.ean8 => 7,
  BarcodeSymbology.upca => 11,
  _ => null,
};

String _digits(String v) => v.replaceAll(RegExp(r'[\s-]'), '');

/// Checks [value] for [s]. For EAN/UPC a value without its check digit is
/// valid (the printer adds it) but the fix offers the full number.
BarcodeCheck checkBarcode(BarcodeSymbology s, String value) {
  final n = _payloadLen(s);
  final v = n == null ? value.trim() : _digits(value);
  final err = barcodeDataError(s, v);
  if (n == null) return BarcodeCheck(err);
  if (err == 'check_digit') {
    final p = v.substring(0, n);
    return BarcodeCheck(err, fixed: '$p${gtinCheckDigit(p)}');
  }
  if (err == null && v.length == n) {
    return BarcodeCheck(null, fixed: '$v${gtinCheckDigit(v)}');
  }
  return BarcodeCheck(err);
}

/// Arabic explanation of a [BarcodeCheck.reason].
String barcodeReasonAr(BarcodeSymbology s, String reason) {
  final n = _payloadLen(s);
  return switch (reason) {
    'empty' => 'قيمة الباركود فارغة.',
    'charset' => n == null ? 'الباركود يحتوي رموزاً غير مدعومة.' : 'هذا النوع يقبل أرقاماً فقط.',
    'length' => 'عدد الأرقام يجب أن يكون $n أو ${n! + 1} (مع رقم التحقق).',
    'check_digit' => 'رقم التحقق (آخر رقم) غير صحيح، غالباً بسبب خطأ في الكتابة.',
    'too_long' => 'القيمة أطول من المسموح لهذا النوع.',
    _ => 'قيمة الباركود غير صالحة.',
  };
}

/// Generates an in-store number. GTINs use the GS1 *restricted
/// circulation* prefix (EAN-13 `20`–`29`, EAN-8 `2`, UPC-A number system
/// `2`), so a generated code can never collide with a real product's GTIN;
/// it is valid only inside the shop. Code 128/39 get `SLS` + 8 digits.
String generateBarcode(BarcodeSymbology s, {Random? random}) {
  final r = random ?? Random.secure();
  String digits(int k) => List.generate(k, (_) => r.nextInt(10)).join();
  String gtin(String payload) => '$payload${gtinCheckDigit(payload)}';
  return switch (s) {
    BarcodeSymbology.ean13 => gtin('2${r.nextInt(10)}${digits(10)}'),
    BarcodeSymbology.ean8 => gtin('2${digits(6)}'),
    BarcodeSymbology.upca => gtin('2${digits(10)}'),
    BarcodeSymbology.code128 || BarcodeSymbology.code39 => 'SLS${digits(8)}',
    // GTIN-14 from an in-store EAN-13 (restricted prefix), no other AIs.
    BarcodeSymbology.gs1128 => '(01)0${gtin('2${r.nextInt(10)}${digits(10)}')}',
  };
}
