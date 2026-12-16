import 'package:meta/meta.dart';

/// Neutral product contract for exchanging data with external systems
/// (e.g. Fatoora) without assuming their internal schema.
///
/// Prices are carried as integer minor units ([priceMinor], e.g. halalas)
/// with [currencyDecimals], so no floating point is involved. This package
/// never computes prices or taxes; it only carries what the source system
/// says.
@immutable
class ProductDto {
  ProductDto({
    required this.sku,
    required this.nameAr,
    this.nameEn,
    required this.priceMinor,
    required this.currency,
    this.currencyDecimals = 2,
    this.unit,
    List<String> barcodes = const [],
    this.externalId,
  }) : barcodes = List.unmodifiable(barcodes) {
    _require(sku.trim().isNotEmpty && sku.length <= 64, 'sku');
    _require(nameAr.trim().isNotEmpty && nameAr.length <= 300, 'name_ar');
    _require(nameEn == null || nameEn!.length <= 300, 'name_en');
    _require(priceMinor >= 0, 'price_minor');
    _require(RegExp(r'^[A-Z]{3}$').hasMatch(currency), 'currency');
    _require(currencyDecimals >= 0 && currencyDecimals <= 4, 'currency_decimals');
    _require(
      barcodes.length <= 20 && barcodes.every((b) => b.isNotEmpty && b.length <= 64),
      'barcodes',
    );
  }

  final String sku;
  final String nameAr;
  final String? nameEn;
  final int priceMinor;
  final String currency;
  final int currencyDecimals;
  final String? unit;
  final List<String> barcodes;
  final String? externalId;

  factory ProductDto.fromJson(Map<String, Object?> j) {
    T req<T>(String k) {
      final v = j[k];
      if (v is! T) throw FormatException('ProductDto.$k: expected $T');
      return v;
    }

    T? opt<T>(String k) {
      final v = j[k];
      if (v == null) return null;
      if (v is T) return v as T;
      throw FormatException('ProductDto.$k: expected $T');
    }

    final rawBarcodes = opt<List<Object?>>('barcodes') ?? const [];
    try {
      return ProductDto(
        sku: req<String>('sku'),
        nameAr: req<String>('name_ar'),
        nameEn: opt<String>('name_en'),
        priceMinor: req<int>('price_minor'),
        currency: req<String>('currency'),
        currencyDecimals: opt<int>('currency_decimals') ?? 2,
        unit: opt<String>('unit'),
        barcodes: [
          for (final b in rawBarcodes)
            if (b is String)
              b
            else
              throw const FormatException('ProductDto.barcodes: expected strings'),
        ],
        externalId: opt<String>('external_id'),
      );
    } on ArgumentError catch (e) {
      throw FormatException('ProductDto: invalid ${e.name}');
    }
  }

  Map<String, Object?> toJson() => {
    'sku': sku,
    'name_ar': nameAr,
    if (nameEn != null) 'name_en': nameEn,
    'price_minor': priceMinor,
    'currency': currency,
    'currency_decimals': currencyDecimals,
    if (unit != null) 'unit': unit,
    'barcodes': barcodes,
    if (externalId != null) 'external_id': externalId,
  };

  /// Decimal price string, e.g. 1250 minor -> "12.50".
  String get priceDecimal {
    if (currencyDecimals == 0) return '$priceMinor';
    final s = priceMinor.toString().padLeft(currencyDecimals + 1, '0');
    return '${s.substring(0, s.length - currencyDecimals)}.${s.substring(s.length - currencyDecimals)}';
  }

  /// Flat record using the standard field names that label templates bind
  /// to (`sku`, `name_ar`, `name_en`, `price`, `currency`, `unit`,
  /// `barcode`).
  Map<String, Object?> toMergeRecord() => {
    'sku': sku,
    'name_ar': nameAr,
    'name_en': nameEn,
    'price': priceDecimal,
    'price_minor': priceMinor,
    'currency': currency,
    'unit': unit,
    'barcode': barcodes.isEmpty ? null : barcodes.first,
    'external_id': externalId,
  };
}

/// One line of an invoice that should produce [copies] labels.
@immutable
class InvoiceLabelDto {
  InvoiceLabelDto({
    required this.invoiceNo,
    required this.product,
    required this.copies,
    this.issuedAt,
  }) {
    _require(invoiceNo.trim().isNotEmpty && invoiceNo.length <= 64, 'invoice_no');
    _require(copies >= 1 && copies <= 10000, 'copies');
  }

  final String invoiceNo;
  final ProductDto product;
  final int copies;
  final DateTime? issuedAt;

  factory InvoiceLabelDto.fromJson(Map<String, Object?> j) {
    final p = j['product'];
    final inv = j['invoice_no'];
    final copies = j['copies'];
    final at = j['issued_at'];
    if (p is! Map<String, Object?>) {
      throw const FormatException('InvoiceLabelDto.product');
    }
    if (inv is! String) {
      throw const FormatException('InvoiceLabelDto.invoice_no');
    }
    if (copies is! int) throw const FormatException('InvoiceLabelDto.copies');
    if (at != null && (at is! String || DateTime.tryParse(at) == null)) {
      throw const FormatException('InvoiceLabelDto.issued_at');
    }
    try {
      return InvoiceLabelDto(
        invoiceNo: inv,
        product: ProductDto.fromJson(p),
        copies: copies,
        issuedAt: at == null ? null : DateTime.parse(at as String),
      );
    } on ArgumentError catch (e) {
      throw FormatException('InvoiceLabelDto: invalid ${e.name}');
    }
  }

  Map<String, Object?> toJson() => {
    'invoice_no': invoiceNo,
    'product': product.toJson(),
    'copies': copies,
    if (issuedAt != null) 'issued_at': issuedAt!.toUtc().toIso8601String(),
  };

  Map<String, Object?> toMergeRecord() => {
    ...product.toMergeRecord(),
    'invoice_no': invoiceNo,
    if (issuedAt != null) 'issued_at': issuedAt!.toIso8601String(),
  };
}

void _require(bool ok, String name) {
  if (!ok) throw ArgumentError.value(null, name, 'invalid');
}
