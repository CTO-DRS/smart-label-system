import 'package:meta/meta.dart';

/// One product of the local library (pure Dart; the app stores it in the
/// `products` table). Prices are integer minor units (halalas).
@immutable
class ProductRecord {
  const ProductRecord({
    this.id = '',
    required this.name,
    this.sku = '',
    this.barcode,
    this.priceMinor = 0,
    this.currency = 'SAR',
    this.unit,
    this.expiryDays,
    this.notes,
    this.imageAssetId,
    this.defaultTemplateId,
  });

  final String id;
  final String name;
  final String sku;
  final String? barcode;
  final int priceMinor;
  final String currency;
  final String? unit;

  /// Shelf life in days (expiry date = print date + days).
  final int? expiryDays;
  final String? notes;
  final String? imageAssetId;

  /// Built-in template printed from the library (0.5.0), or null.
  final String? defaultTemplateId;

  ProductRecord copyWith({String? id, String? sku, String? defaultTemplateId}) => ProductRecord(
    id: id ?? this.id,
    name: name,
    sku: sku ?? this.sku,
    barcode: barcode,
    priceMinor: priceMinor,
    currency: currency,
    unit: unit,
    expiryDays: expiryDays,
    notes: notes,
    imageAssetId: imageAssetId,
    defaultTemplateId: defaultTemplateId ?? this.defaultTemplateId,
  );

  /// `12.50` from 1250 minor units.
  String get priceText => formatMinor(priceMinor);

  /// Values keyed like the design fields (`name`, `price`, `barcode` …),
  /// for filling a design or a batch record.
  Map<String, String> fields({DateTime? today}) => {
    'name': name,
    'price': '$priceText $currency',
    'barcode': ?barcode,
    if (sku.isNotEmpty) 'sku': sku,
    'unit': ?unit,
    if (expiryDays != null && today != null)
      'expiry': _date(today.add(Duration(days: expiryDays!))),
    'notes': ?notes,
  };

  /// Field → error code (`required`, `price`, `currency`, `barcode`,
  /// `expiry`); empty when valid. The app maps codes to Arabic messages.
  Map<String, String> validate() => {
    if (name.trim().isEmpty) 'name': 'required',
    if (name.length > 300) 'name': 'tooLong',
    if (priceMinor < 0) 'price': 'price',
    if (!RegExp(r'^[A-Z]{3}$').hasMatch(currency)) 'currency': 'currency',
    if (barcode != null && barcodeError(barcode!) != null) 'barcode': barcodeError(barcode!)!,
    if (expiryDays != null && (expiryDays! < 0 || expiryDays! > 3650)) 'expiry': 'expiry',
  };

  @override
  bool operator ==(Object other) =>
      other is ProductRecord &&
      other.id == id &&
      other.name == name &&
      other.sku == sku &&
      other.barcode == barcode &&
      other.priceMinor == priceMinor &&
      other.currency == currency &&
      other.unit == unit &&
      other.expiryDays == expiryDays &&
      other.notes == notes &&
      other.imageAssetId == imageAssetId &&
      other.defaultTemplateId == defaultTemplateId;

  @override
  int get hashCode => Object.hash(id, name, sku, barcode, priceMinor, currency, unit, expiryDays);

  @override
  String toString() => 'ProductRecord($name, $sku, $barcode, $priceMinor $currency)';
}

String _date(DateTime d) =>
    '${d.year}-${d.month.toString().padLeft(2, '0')}-${d.day.toString().padLeft(2, '0')}';

/// Arabic-Indic and Persian digits → ASCII; Arabic decimal/thousands
/// separators → `.` / nothing.
String latinDigits(String s) {
  final b = StringBuffer();
  for (final r in s.runes) {
    if (r >= 0x0660 && r <= 0x0669) {
      b.writeCharCode(0x30 + r - 0x0660);
    } else if (r >= 0x06F0 && r <= 0x06F9) {
      b.writeCharCode(0x30 + r - 0x06F0);
    } else if (r == 0x066B) {
      b.write('.');
    } else if (r != 0x066C) {
      b.writeCharCode(r);
    }
  }
  return b.toString();
}

/// Parses a price typed by a person (`12.5`, `١٢٫٥٠`, `12,50`, `1,250.00`,
/// `12.50 ر.س`) into minor units; `null` when it is not a price.
int? parsePriceMinor(String input, {int decimals = 2}) {
  final m = RegExp(r'-?\d[\d.,]*').firstMatch(latinDigits(input));
  if (m == null) return null;
  var s = m[0]!.replaceAll(RegExp(r'[.,]+$'), '');
  if (s.contains(',') && s.contains('.')) {
    s = s.replaceAll(',', '');
  } else if (s.contains(',')) {
    final parts = s.split(',');
    s = parts.length == 2 && parts[1].length <= decimals ? '${parts[0]}.${parts[1]}' : parts.join();
  }
  final v = num.tryParse(s);
  if (v == null || v < 0) return null;
  var f = 1;
  for (var i = 0; i < decimals; i++) {
    f *= 10;
  }
  return (v * f).round();
}

String formatMinor(int minor, {int decimals = 2}) {
  var f = 1;
  for (var i = 0; i < decimals; i++) {
    f *= 10;
  }
  final whole = minor ~/ f, frac = (minor % f).toString().padLeft(decimals, '0');
  return decimals == 0 ? '$whole' : '$whole.$frac';
}

/// `null` when [code] is a plausible product code: up to 64 printable
/// characters; an 8/12/13/14-digit number must carry a correct GTIN check
/// digit. Otherwise `digits`, `checkDigit` or `tooLong`.
String? barcodeError(String code) {
  final c = latinDigits(code.trim());
  if (c.isEmpty || c.length > 64) return 'tooLong';
  if (!RegExp(r'^\d+$').hasMatch(c)) {
    return RegExp(r'^[\x21-\x7E]+$').hasMatch(c) ? null : 'digits';
  }
  if (![8, 12, 13, 14].contains(c.length)) return null;
  var sum = 0;
  final payload = c.substring(0, c.length - 1);
  for (var i = 0; i < payload.length; i++) {
    final d = payload.codeUnitAt(payload.length - 1 - i) - 0x30;
    sum += i.isEven ? d * 3 : d;
  }
  final check = (10 - sum % 10) % 10;
  return check == c.codeUnitAt(c.length - 1) - 0x30 ? null : 'checkDigit';
}
