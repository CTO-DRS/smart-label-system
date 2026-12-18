import 'package:meta/meta.dart';

import '../validation/barcode_rules.dart';

/// What the value field of a variable-measure EAN-13 carries.
enum VmValueKind { weight, price }

/// Layout of a variable-measure (restricted circulation) EAN-13 with a GS1
/// prefix 20–29.
///
/// GS1 General Specifications R26.0 §2.1.11.4: prefixes 02 and 20–29 are
/// for restricted distribution and "each GS1 Member Organisation is
/// entitled to assign the prefixes to be used for these element strings in
/// its country". The split into item code, optional price check digit and
/// weight/price digits is therefore set by the retailer or the local GS1
/// office and scale vendor — this app never assumes one: the user enters
/// the layout their store uses.
@immutable
class VariableMeasureLayout {
  const VariableMeasureLayout({
    required this.prefix,
    required this.itemDigits,
    required this.kind,
    required this.valueDigits,
    required this.decimals,
    this.priceCheckDigit = false,
  });

  /// Two digits, 20–29.
  final String prefix;
  final int itemDigits;
  final VmValueKind kind;

  /// Weight or price digits (4 or 5 when [priceCheckDigit]).
  final int valueDigits;

  /// Implied decimals of the value: 3 for kilograms in grams, 2 for halalas.
  final int decimals;

  /// A price/weight check digit (GenSpecs §7.9.2–§7.9.4) sits just before
  /// the value field.
  final bool priceCheckDigit;

  /// Null when usable, else `prefix`, `digits` (12 data digits are needed:
  /// prefix + item + check + value), `value_digits`, `decimals`.
  String? get error {
    if (!RegExp(r'^2\d$').hasMatch(prefix)) return 'prefix';
    if (itemDigits < 1 || valueDigits < 1) return 'digits';
    if (priceCheckDigit && valueDigits != 4 && valueDigits != 5) return 'value_digits';
    if (decimals < 0 || decimals > 5) return 'decimals';
    final total = prefix.length + itemDigits + (priceCheckDigit ? 1 : 0) + valueDigits;
    return total == 12 ? null : 'digits';
  }

  Map<String, Object?> toJson() => {
    'prefix': prefix,
    'item': itemDigits,
    'kind': kind.name,
    'value': valueDigits,
    'dec': decimals,
    'pcd': priceCheckDigit,
  };

  static VariableMeasureLayout? fromJson(Map<String, Object?> j) {
    try {
      return VariableMeasureLayout(
        prefix: j['prefix']! as String,
        itemDigits: j['item']! as int,
        kind: VmValueKind.values.byName(j['kind']! as String),
        valueDigits: j['value']! as int,
        decimals: j['dec']! as int,
        priceCheckDigit: j['pcd'] == true,
      );
    } on Object {
      return null;
    }
  }

  /// The 13-digit code for [itemCode] and [value] in the field's integer
  /// units (grams for 3 decimals, halalas for 2). Throws [ArgumentError].
  String encode(String itemCode, int value) {
    final e = error;
    if (e != null) throw ArgumentError('layout: $e');
    if (!RegExp('^\\d{$itemDigits}\$').hasMatch(itemCode)) {
      throw ArgumentError.value(itemCode, 'itemCode', 'needs $itemDigits digits');
    }
    final v = value.toString();
    if (value < 0 || v.length > valueDigits) {
      throw ArgumentError.value(value, 'value', 'does not fit $valueDigits digits');
    }
    final field = v.padLeft(valueDigits, '0');
    final pcd = priceCheckDigit ? '${priceFieldCheckDigit(field)}' : '';
    final data = '$prefix$itemCode$pcd$field';
    return '$data${gtinCheckDigit(data)}';
  }

  /// Reads a code made with this layout, or null when it does not match
  /// (length, prefix, EAN check digit or price check digit).
  ({String itemCode, int value})? decode(String code) {
    if (error != null || !RegExp(r'^\d{13}$').hasMatch(code)) return null;
    if (!code.startsWith(prefix)) return null;
    if (gtinCheckDigit(code.substring(0, 12)) != code.codeUnitAt(12) - 48) return null;
    var i = prefix.length;
    final item = code.substring(i, i += itemDigits);
    String? pcd;
    if (priceCheckDigit) pcd = code.substring(i, ++i);
    final field = code.substring(i, i + valueDigits);
    if (pcd != null && '${priceFieldCheckDigit(field)}' != pcd) return null;
    return (itemCode: item, value: int.parse(field));
  }
}

// Weighting factors of GenSpecs §7.9.2: each digit maps to its weighted
// product (tables "Weighting factor 2-", "3", "5+", "5-").
const _w2m = [0, 2, 4, 6, 8, 9, 1, 3, 5, 7];
const _w3 = [0, 3, 6, 9, 2, 5, 8, 1, 4, 7];
const _w5p = [0, 5, 1, 6, 2, 7, 3, 8, 4, 9];
const _w5m = [0, 5, 9, 4, 8, 3, 7, 2, 6, 1];

/// Check digit for a 4- or 5-digit price/weight field (GenSpecs §7.9.3:
/// factors 2-, 2-, 3, 5-; sum × 3, units digit. §7.9.4: factors 5+, 2-,
/// 5-, 5+, 2-; 10 − units digit of the sum, then the digit whose 5-
/// product equals it).
int priceFieldCheckDigit(String field) {
  if (!RegExp(r'^\d{4,5}$').hasMatch(field)) {
    throw ArgumentError.value(field, 'field', 'needs 4 or 5 digits');
  }
  final d = [for (final c in field.codeUnits) c - 48];
  if (d.length == 4) {
    final sum = _w2m[d[0]] + _w2m[d[1]] + _w3[d[2]] + _w5m[d[3]];
    return (sum * 3) % 10;
  }
  final sum = _w5p[d[0]] + _w2m[d[1]] + _w5m[d[2]] + _w5p[d[3]] + _w2m[d[4]];
  final target = (10 - sum % 10) % 10;
  return _w5m.indexOf(target);
}

/// Price in minor units for [weightGrams] at [unitPriceMinorPerKg],
/// rounded half up with integer arithmetic.
int priceForWeight(int weightGrams, int unitPriceMinorPerKg) {
  if (weightGrams < 0 || unitPriceMinorPerKg < 0) throw ArgumentError('negative');
  return (weightGrams * unitPriceMinorPerKg + 500) ~/ 1000;
}

/// `12.50 ر.س` (or `12.50 SAR`) for [minor] halalas.
String formatSar(int minor, {bool arabicSymbol = true}) {
  final neg = minor < 0;
  final a = minor.abs();
  final s = '${a ~/ 100}.${(a % 100).toString().padLeft(2, '0')}';
  return '${neg ? '-' : ''}$s ${arabicSymbol ? 'ر.س' : 'SAR'}';
}
