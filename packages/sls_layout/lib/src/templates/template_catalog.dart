import 'package:meta/meta.dart';
import 'package:sls_core/sls_core.dart';

import 'template_builder.dart';

part 'template_layouts.dart';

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
}
