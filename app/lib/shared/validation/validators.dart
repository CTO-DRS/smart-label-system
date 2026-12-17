import 'package:sls_import/sls_import.dart';

import '../l10n/gen/app_localizations.dart';

/// Inline form validators with Arabic/English messages (shown under the
/// field while typing, via `autovalidateMode: onUserInteraction`).
class Validators {
  const Validators(this.l);
  final AppLocalizations l;

  String? required(String? v) => (v == null || v.trim().isEmpty) ? l.vRequired : null;

  String? maxLen(String? v, int max) => (v ?? '').length > max ? l.vTooLong : null;

  /// Optional price; Arabic digits and `٫` are accepted.
  String? price(String? v, {bool required = false}) {
    if (v == null || v.trim().isEmpty) return required ? l.vRequired : null;
    return parsePriceMinor(v) == null ? l.vNumber : null;
  }

  /// A decimal number in [min, max] (millimetres, copies …).
  String? number(String? v, {num? min, num? max, bool required = true}) {
    if (v == null || v.trim().isEmpty) return required ? l.vRequired : null;
    final n = num.tryParse(latinDigits(v.trim()).replaceAll('٫', '.'));
    if (n == null) return l.vNumber;
    if ((min != null && n < min) || (max != null && n > max)) {
      return l.vRange('${min ?? ''}', '${max ?? ''}');
    }
    return null;
  }

  String? days(String? v) {
    if (v == null || v.trim().isEmpty) return null;
    final n = int.tryParse(latinDigits(v.trim()));
    return n == null || n < 0 || n > 3650 ? l.vWholeDays : null;
  }

  String? currency(String? v) =>
      RegExp(r'^[A-Za-z]{3}$').hasMatch((v ?? '').trim()) ? null : l.vCurrency;

  String? barcode(String? v) {
    if (v == null || v.trim().isEmpty) return null;
    return switch (barcodeError(v)) {
      'digits' => l.vBarcodeDigits,
      'checkDigit' => l.vBarcodeCheck,
      'tooLong' => l.vTooLong,
      _ => null,
    };
  }

  String? ipv4(String? v) {
    final p = (v ?? '').trim().split('.');
    final ok =
        p.length == 4 &&
        p.every((x) {
          final n = int.tryParse(x) ?? -1;
          return n >= 0 && n <= 255;
        });
    return ok ? null : l.vIp;
  }
}
