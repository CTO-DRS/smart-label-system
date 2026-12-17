import 'package:sls_import/sls_import.dart';

/// The wizard answer for a bar code: EAN-13 for 13 digits, else Code 128.
Map<String, Object?> barcodeAnswerOf(String code) => {
  'type': RegExp(r'^\d{13}$').hasMatch(code) ? 'ean13' : 'code128',
  'value': code,
};

/// Wizard answers filled from a library product (name, price, bar code).
Map<String, Object?> wizardAnswersOf(ProductRecord p) => {
  'name': p.name,
  if (p.priceMinor > 0) 'price': {'amount': p.priceText, 'currency': p.currency},
  if (p.barcode != null) 'barcode': barcodeAnswerOf(p.barcode!),
};
