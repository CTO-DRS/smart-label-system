import 'package:meta/meta.dart';
import 'package:sls_core/sls_core.dart';
import 'package:sls_layout/sls_layout.dart';

/// What the label is for (`purpose` question).
enum LabelPurpose { product, shelf, shipping, asset, food, pharmacy, jewelry, clothing, custom }

enum LabelLanguage { ar, en, both }

/// The wizard answers in typed form. Unknown or skipped values are null.
@immutable
class WizardAnswers {
  const WizardAnswers({
    this.purpose = LabelPurpose.product,
    this.name,
    this.nameEn,
    this.address,
    this.price,
    this.currency = 'SAR',
    this.symbology,
    this.qr = false,
    this.code,
    this.dateKind,
    this.hijri = false,
    this.date,
    this.batch,
    this.extra,
    this.language = LabelLanguage.ar,
    this.widthHmm = 5000,
    this.heightHmm = 2500,
  });

  factory WizardAnswers.fromMap(Map<String, Object?> a) {
    Map<String, Object?> m(String k) => (a[k] as Map?)?.cast<String, Object?>() ?? const {};
    String? s(Object? v) => (v == null || '$v'.trim().isEmpty) ? null : '$v'.trim();
    final money = m('price');
    final bc = m('barcode');
    final type = s(bc['type']);
    final dt = m('date');
    final size = m('size');
    return WizardAnswers(
      purpose: LabelPurpose.values.asNameMap()[a['purpose']] ?? LabelPurpose.product,
      name: s(a['name']),
      nameEn: s(a['nameEn']),
      address: s(a['address']),
      price: num.tryParse(_latin(s(money['amount']) ?? '')),
      currency: s(money['currency']) ?? 'SAR',
      symbology: BarcodeSymbology.values.asNameMap()[type],
      qr: type == 'qr',
      code: s(bc['value']),
      dateKind: s(dt['kind']),
      hijri: dt['calendar'] == 'hijri',
      date: dt['value'] == null ? null : parseLooseDate('${dt['value']}'),
      batch: s(a['batch']),
      extra: s(a['extra']),
      language: LabelLanguage.values.asNameMap()[a['language']] ?? LabelLanguage.ar,
      widthHmm: (size['w'] as num?)?.round() ?? 5000,
      heightHmm: (size['h'] as num?)?.round() ?? 2500,
    );
  }

  final LabelPurpose purpose;
  final String? name, nameEn, address;
  final num? price;
  final String currency;
  final BarcodeSymbology? symbology;
  final bool qr;
  final String? code;

  /// `expiry` or `production`.
  final String? dateKind;
  final bool hijri;
  final DateTime? date;
  final String? batch;

  /// Purpose-specific line: garment size, gold weight/karat, …
  final String? extra;
  final LabelLanguage language;
  final int widthHmm, heightHmm;

  bool get hasCode => (symbology != null || qr) && code != null;
  bool get arabic => language != LabelLanguage.en;
  bool get english => language != LabelLanguage.ar;

  /// Price-led purposes put the price first in the hierarchy.
  bool get priceLed =>
      price != null && const {LabelPurpose.shelf, LabelPurpose.product}.contains(purpose);

  String? get priceText {
    final p = price;
    if (p == null) return null;
    final v = p.toStringAsFixed(2);
    if (currency == 'SAR') return arabic ? '$v ر.س' : 'SAR $v';
    return '$v $currency';
  }

  String? get dateText {
    final d = date;
    if (d == null) return null;
    final parts = hijri ? hijriParts(d) : gregorianParts(d);
    final v =
        formatDatePattern(parts, 'yyyy/MM/dd', const []) + (hijri ? (arabic ? 'هـ' : ' AH') : '');
    final exp = dateKind != 'production';
    if (arabic) return '${exp ? 'انتهاء' : 'إنتاج'}: $v';
    return '${exp ? 'EXP' : 'MFG'} $v';
  }

  String? get batchText => batch == null ? null : (arabic ? 'تشغيلة: $batch' : 'LOT $batch');
}

String _latin(String s) {
  final b = StringBuffer();
  for (final r in s.runes) {
    if (r >= 0x0660 && r <= 0x0669) {
      b.writeCharCode(r - 0x0660 + 48);
    } else if (r == 0x066B) {
      b.write('.');
    } else {
      b.writeCharCode(r);
    }
  }
  return b.toString();
}
