import 'package:meta/meta.dart';
import 'package:sls_core/sls_core.dart';

import 'template_builder.dart';

/// A template category (seeded into the `template_categories` table).
@immutable
class TemplateCategory {
  const TemplateCategory(this.key, this.nameAr, this.nameEn, this.sort);
  final String key;
  final String nameAr;
  final String nameEn;
  final int sort;
}

/// A built-in template at one label size.
@immutable
class LabelTemplate {
  const LabelTemplate({
    required this.id,
    required this.category,
    required this.nameAr,
    required this.nameEn,
    required this.width,
    required this.height,
    required this.layout,
  });

  final String id;
  final TemplateCategory category;
  final String nameAr;
  final String nameEn;

  /// Size in hmm.
  final int width;
  final int height;
  final void Function(RelativeLayout l) layout;

  String get sizeLabel => '${formatMm(Hmm(width))}×${formatMm(Hmm(height))} mm';

  /// Creates a fresh document from this template.
  LabelDocument instantiate({required String id, String? name}) {
    final l = RelativeLayout(width, height);
    layout(l);
    return LabelDocument(
      id: id,
      name: name ?? nameAr,
      canvas: LabelCanvas(width: width, height: height),
      elements: l.build(),
      meta: {'templateId': this.id},
    );
  }
}

/// Built-in catalog. Every template is at most 104 mm wide (the TLP 2844
/// print width) and uses the standard product field names from
/// `sls_integration` (`name_ar`, `price`, `barcode`, `sku`, `unit`, ...).
abstract final class TemplateCatalog {
  static const product = TemplateCategory('product', 'منتج', 'Product', 1);
  static const price = TemplateCategory('price', 'سعر', 'Price', 2);
  static const inventory = TemplateCategory('inventory', 'جرد ومخزون', 'Inventory', 3);
  static const barcode = TemplateCategory('barcode', 'باركود', 'Barcode', 4);
  static const shipping = TemplateCategory('shipping', 'شحن', 'Shipping', 5);
  static const shelf = TemplateCategory('shelf', 'رف', 'Shelf', 6);

  static const List<TemplateCategory> categories = [
    product,
    price,
    inventory,
    barcode,
    shipping,
    shelf,
  ];

  static final List<LabelTemplate> all = List.unmodifiable([
    for (final s in const [(50, 25), (58, 40), (100, 50)])
      _t(product, 'ملصق منتج', 'Product label', s, _product),
    for (final s in const [(40, 30), (50, 25), (58, 40)])
      _t(price, 'ملصق سعر', 'Price tag', s, _price),
    for (final s in const [(50, 25), (100, 50)])
      _t(inventory, 'ملصق جرد', 'Inventory label', s, _inventory),
    for (final s in const [(40, 30), (50, 25)])
      _t(barcode, 'باركود فقط', 'Barcode only', s, _barcode),
    for (final s in const [(100, 150), (100, 50)])
      _t(shipping, 'ملصق شحن', 'Shipping label', s, _shipping),
    for (final s in const [(100, 30), (58, 40)]) _t(shelf, 'ملصق رف', 'Shelf label', s, _shelf),
  ]);

  static LabelTemplate? byId(String id) {
    for (final t in all) {
      if (t.id == id) return t;
    }
    return null;
  }

  static List<LabelTemplate> inCategory(String key) => [
    for (final t in all)
      if (t.category.key == key) t,
  ];

  static LabelTemplate _t(
    TemplateCategory c,
    String ar,
    String en,
    (int, int) mm,
    void Function(RelativeLayout) layout,
  ) => LabelTemplate(
    id: '${c.key}_${mm.$1}x${mm.$2}',
    category: c,
    nameAr: ar,
    nameEn: en,
    width: mm.$1 * hmmPerMm,
    height: mm.$2 * hmmPerMm,
    layout: layout,
  );

  static bool _wide(RelativeLayout l) => l.width >= l.height * 1.8;

  static void _product(RelativeLayout l) {
    l.text(0, 0, 1, 0.24, 'اسم المنتج', field: 'name_ar', bold: true, align: TextAlignment.center);
    l.text(
      0,
      0.24,
      1,
      0.16,
      'Product name',
      field: 'name_en',
      align: TextAlignment.center,
      scale: 0.9,
    );
    l.barcode(0.05, 0.42, 0.9, 0.38);
    l.text(0, 0.82, 0.5, 0.18, '0.00', field: 'price', format: 'currency:SAR:2:ar', bold: true);
    l.text(0.5, 0.82, 0.5, 0.18, 'SKU', field: 'sku', align: TextAlignment.end, scale: 0.8);
  }

  static void _price(RelativeLayout l) {
    l.border();
    l.text(0.03, 0.02, 0.94, 0.26, 'اسم المنتج', field: 'name_ar', align: TextAlignment.center);
    l.text(
      0.03,
      0.3,
      0.94,
      0.42,
      '0.00',
      field: 'price',
      format: 'price:2',
      bold: true,
      align: TextAlignment.center,
    );
    l.text(
      0.03,
      0.74,
      0.94,
      0.22,
      'ر.س / حبة',
      field: 'unit',
      format: 'prefix:ر.س / ',
      align: TextAlignment.center,
      scale: 0.8,
    );
  }

  static void _inventory(RelativeLayout l) {
    if (_wide(l)) {
      l.text(0, 0, 0.6, 0.3, 'اسم الصنف', field: 'name_ar', bold: true);
      l.text(0, 0.32, 0.6, 0.2, 'SKU-0001', field: 'sku');
      l.text(0, 0.55, 0.6, 0.2, 'الموقع: A-01', field: 'location', format: 'prefix:الموقع: ');
      l.qr(0.68, 0, 0.32, sample: 'SKU-0001', field: 'sku');
      l.barcode(
        0,
        0.78,
        0.6,
        0.22,
        symbology: BarcodeSymbology.code128,
        sample: 'SKU-0001',
        field: 'sku',
      );
    } else {
      l.text(0, 0, 1, 0.3, 'اسم الصنف', field: 'name_ar', bold: true, align: TextAlignment.center);
      l.barcode(
        0.05,
        0.32,
        0.9,
        0.46,
        symbology: BarcodeSymbology.code128,
        sample: 'SKU-0001',
        field: 'sku',
      );
      l.text(0, 0.8, 1, 0.2, 'SKU-0001', field: 'sku', align: TextAlignment.center);
    }
  }

  static void _barcode(RelativeLayout l) {
    l.barcode(0.03, 0.05, 0.94, 0.7);
    l.text(0, 0.78, 1, 0.22, 'اسم المنتج', field: 'name_ar', align: TextAlignment.center);
  }

  static void _shipping(RelativeLayout l) {
    final tall = l.height > l.width;
    l.border(radius: 0, stroke: 40);
    if (tall) {
      l.text(
        0.03,
        0.01,
        0.94,
        0.06,
        'من: المرسل',
        field: 'sender',
        format: 'prefix:من: ',
        bold: true,
      );
      l.text(0.03, 0.08, 0.94, 0.05, 'عنوان المرسل', field: 'sender_address', scale: 0.9);
      l.hLine(0.15, stroke: 40);
      l.text(
        0.03,
        0.17,
        0.94,
        0.08,
        'إلى: المستلم',
        field: 'recipient',
        format: 'prefix:إلى: ',
        bold: true,
      );
      l.text(0.03, 0.26, 0.94, 0.06, 'عنوان المستلم', field: 'recipient_address');
      l.text(0.03, 0.33, 0.94, 0.06, '05xxxxxxxx', field: 'phone');
      l.hLine(0.41, stroke: 40);
      l.barcode(
        0.05,
        0.44,
        0.9,
        0.22,
        symbology: BarcodeSymbology.code128,
        sample: 'SHP000123',
        field: 'tracking',
      );
      l.qr(0.35, 0.7, 0.3, sample: 'SHP000123', field: 'tracking');
    } else {
      l.text(
        0.02,
        0,
        0.62,
        0.22,
        'إلى: المستلم',
        field: 'recipient',
        format: 'prefix:إلى: ',
        bold: true,
      );
      l.text(0.02, 0.24, 0.62, 0.18, 'عنوان المستلم', field: 'recipient_address');
      l.text(0.02, 0.44, 0.62, 0.16, '05xxxxxxxx', field: 'phone');
      l.barcode(
        0.02,
        0.64,
        0.62,
        0.36,
        symbology: BarcodeSymbology.code128,
        sample: 'SHP000123',
        field: 'tracking',
      );
      l.qr(0.7, 0.05, 0.28, sample: 'SHP000123', field: 'tracking');
    }
  }

  static void _shelf(RelativeLayout l) {
    if (_wide(l)) {
      l.text(0, 0, 0.55, 0.5, 'اسم المنتج', field: 'name_ar', bold: true);
      l.text(0, 0.52, 0.55, 0.22, 'Product name', field: 'name_en', scale: 0.9);
      l.barcode(0, 0.76, 0.4, 0.24);
      l.box(0.58, 0, 0.42, 1);
      l.text(
        0.6,
        0.12,
        0.38,
        0.55,
        '0.00',
        field: 'price',
        format: 'price:2',
        bold: true,
        align: TextAlignment.center,
      );
      l.text(
        0.6,
        0.7,
        0.38,
        0.22,
        'ر.س',
        field: 'currency',
        align: TextAlignment.center,
        scale: 0.8,
      );
    } else {
      l.text(
        0,
        0,
        1,
        0.22,
        'اسم المنتج',
        field: 'name_ar',
        bold: true,
        align: TextAlignment.center,
      );
      l.text(
        0,
        0.24,
        1,
        0.38,
        '0.00',
        field: 'price',
        format: 'currency:SAR:2:ar',
        bold: true,
        align: TextAlignment.center,
      );
      l.barcode(0.1, 0.66, 0.8, 0.34);
    }
  }
}
