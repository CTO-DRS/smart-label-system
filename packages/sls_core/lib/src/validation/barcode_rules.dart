import '../document/elements.dart';
import '../gs1/gs1_element_string.dart';

/// Returns `null` when [data] is valid for [symbology], otherwise a short
/// machine-readable reason code.
///
/// For EAN-13 / EAN-8 / UPC-A the data may be given with or without the
/// trailing check digit; when present it must be correct.
String? barcodeDataError(BarcodeSymbology symbology, String data) {
  if (data.isEmpty) return 'empty';
  switch (symbology) {
    case BarcodeSymbology.code128:
      if (data.length > 80) return 'too_long';
      for (final c in data.codeUnits) {
        if (c < 32 || c > 126) return 'charset';
      }
      return null;
    case BarcodeSymbology.code39:
      if (data.length > 43) return 'too_long';
      if (!RegExp(r'^[0-9A-Z \-.$/+%]+$').hasMatch(data)) return 'charset';
      return null;
    case BarcodeSymbology.ean13:
      return _gtin(data, 12);
    case BarcodeSymbology.ean8:
      return _gtin(data, 7);
    case BarcodeSymbology.upca:
      return _gtin(data, 11);
    case BarcodeSymbology.gs1128:
      return gs1DataError(data);
  }
}

String? _gtin(String data, int payloadLen) {
  if (!RegExp(r'^[0-9]+$').hasMatch(data)) return 'charset';
  if (data.length == payloadLen) return null;
  if (data.length != payloadLen + 1) return 'length';
  final expected = gtinCheckDigit(data.substring(0, payloadLen));
  return data.codeUnitAt(payloadLen) - 48 == expected ? null : 'check_digit';
}

/// GS1 mod-10 check digit for a numeric payload (without check digit).
int gtinCheckDigit(String payload) {
  var sum = 0;
  for (var i = 0; i < payload.length; i++) {
    final d = payload.codeUnitAt(payload.length - 1 - i) - 48;
    if (d < 0 || d > 9) throw FormatException('non-digit', payload);
    sum += i.isEven ? d * 3 : d;
  }
  return (10 - sum % 10) % 10;
}
