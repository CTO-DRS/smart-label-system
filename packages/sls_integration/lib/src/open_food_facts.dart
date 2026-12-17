import 'package:meta/meta.dart';

/// Open Food Facts read API (free, no key). Docs:
/// https://openfoodfacts.github.io/openfoodfacts-server/api/ (v3 current,
/// v2 deprecated; reads need only a custom User-Agent; 15 product reads per
/// minute per IP). The app calls it only when the user turned the lookup on
/// in settings (off by default); this file only builds the request and
/// parses the answer, it does no I/O.
abstract final class OpenFoodFacts {
  static const host = 'world.openfoodfacts.org';
  static const userAgent = 'SmartLabelSystem/0.4.0 (https://github.com/CTO-DRS/smart-label-system)';
  static const fields = 'code,product_name,product_name_ar,product_name_en,brands,quantity';

  /// `GET /api/v3/product/{code}?fields=…`; `null` for a code that is not
  /// 8–14 digits (OFF only knows GTINs).
  static Uri? productUri(String code) {
    final c = code.trim();
    if (!RegExp(r'^\d{8,14}$').hasMatch(c)) return null;
    return Uri.https(host, '/api/v3/product/$c', {'fields': fields});
  }

  /// Parses a v3 (or v2) product answer; `null` when not found or empty.
  static OffProduct? parse(Map<String, Object?> json) {
    final status = json['status'];
    final found = status == 1 || status == 'success' || status == 'success_with_warnings';
    final p = json['product'];
    if (!found || p is! Map) return null;
    String? s(String k) {
      final v = p[k];
      return v is String && v.trim().isNotEmpty ? v.trim() : null;
    }

    final name = s('product_name_ar') ?? s('product_name') ?? s('product_name_en');
    if (name == null) return null;
    final code = s('code') ?? (json['code'] is String ? json['code'] as String : '');
    return OffProduct(
      code: code,
      name: name,
      brand: s('brands')?.split(',').first.trim(),
      quantity: s('quantity'),
    );
  }
}

@immutable
class OffProduct {
  const OffProduct({required this.code, required this.name, this.brand, this.quantity});
  final String code;
  final String name;
  final String? brand;
  final String? quantity;

  /// «اسم – العلامة 500 g» style name for the library form.
  String get displayName =>
      [name, if (brand != null && !name.contains(brand!)) brand!, ?quantity].join(' ');
}
