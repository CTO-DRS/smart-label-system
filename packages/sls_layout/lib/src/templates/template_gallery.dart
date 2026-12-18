import 'package:sls_core/sls_core.dart';

import 'template_builder.dart';
import 'template_catalog.dart';

part 'gallery_layouts.dart';

/// Built-in Arabic template gallery (0.5.0): common Saudi label uses, each
/// at the stock sizes sold for it, laid out right-to-left with the bundled
/// IBM Plex Sans Arabic (SIL OFL). Ids start with `g_`.
abstract final class TemplateGallery {
  static const food = TemplateCategory('food', 'أغذية وصلاحية', 'Food & expiry', 7);
  static const pharmacy = TemplateCategory('pharmacy', 'صيدلية', 'Pharmacy', 8);
  static const asset = TemplateCategory('asset', 'أصول', 'Assets', 9);
  static const scale = TemplateCategory('scale', 'ميزان ووزن', 'Scale & weight', 10);
  static const jewelry = TemplateCategory('jewelry', 'مجوهرات', 'Jewelry', 11);
  static const clothing = TemplateCategory('clothing', 'ملابس ومقاسات', 'Clothing', 12);
  static const menu = TemplateCategory('menu', 'مطاعم', 'Restaurants', 13);
  static const gs1 = TemplateCategory('gs1', 'GS1', 'GS1', 14);

  /// Categories used by the gallery (the first three are shared with
  /// [TemplateCatalog]); all are seeded into `template_categories`.
  static const List<TemplateCategory> categories = [
    TemplateCatalog.price,
    TemplateCatalog.shelf,
    TemplateCatalog.shipping,
    food,
    pharmacy,
    asset,
    scale,
    jewelry,
    clothing,
    menu,
    gs1,
  ];

  /// Extra search words per gallery design (Arabic and English).
  static const Map<String, String> _tags = {
    'price': 'سعر تسعير بطاقة price tag',
    'food': 'غذاء طعام صلاحية انتهاء إنتاج تشغيلة food expiry batch',
    'pharmacy': 'دواء صيدلية جرعة مريض pharmacy dose',
    'shelf': 'رف سوبرماركت بقالة shelf',
    'shipping': 'شحن توصيل طرد مستلم shipping parcel',
    'asset': 'أصل عهدة جرد ممتلكات asset inventory',
    'scale': 'ميزان وزن كيلو لحوم خضار scale weight',
    'jewelry': 'مجوهرات ذهب عيار خاتم jewelry gold',
    'clothing': 'ملابس مقاس لون clothing size',
    'menu': 'مطعم منيو قائمة كافيه رمز qr menu',
    'gs1_128': 'gs1 تشغيلة انتهاء لوجستي كرتون gs1-128 logistics',
    'gs1_dm': 'gs1 داتا ماتريكس دواء تتبع datamatrix pharma',
    'bakery': 'مخبز حلويات صنع اليوم bakery',
  };

  static final List<LabelTemplate> all = List.unmodifiable([
    for (final s in const [(40, 30), (50, 30), (58, 40)])
      _t('price', TemplateCatalog.price, 'بطاقة سعر', 'Price tag', s, _gPrice),
    for (final s in const [(58, 40), (100, 50)])
      _t('food', food, 'منتج غذائي بصلاحية', 'Food with expiry', s, _gFood),
    for (final s in const [(58, 40), (100, 50)])
      _t('pharmacy', pharmacy, 'ملصق صيدلية', 'Pharmacy label', s, _gPharmacy),
    for (final s in const [(58, 30), (100, 30)])
      _t('shelf', TemplateCatalog.shelf, 'ملصق رف بالسعر', 'Shelf price label', s, _gShelf),
    for (final s in const [(100, 150), (100, 100)])
      _t('shipping', TemplateCatalog.shipping, 'بوليصة شحن', 'Shipping label', s, _gShipping),
    for (final s in const [(50, 25), (60, 30)])
      _t('asset', asset, 'ملصق أصل', 'Asset tag', s, _gAsset),
    for (final s in const [(58, 40), (60, 60)])
      _t('scale', scale, 'ملصق ميزان', 'Scale label', s, _gScale),
    for (final s in const [(60, 15), (72, 12)])
      _t('jewelry', jewelry, 'ملصق مجوهرات', 'Jewelry tag', s, _gJewelry),
    for (final s in const [(40, 60), (50, 30)])
      _t('clothing', clothing, 'مقاس ملابس', 'Clothing size', s, _gClothing),
    for (final s in const [(50, 50), (100, 100)])
      _t('menu', menu, 'منيو QR', 'QR menu', s, _gMenu),
    for (final s in const [(100, 50), (100, 70)])
      _t('gs1_128', gs1, 'GS1-128 تشغيلة وصلاحية', 'GS1-128 batch & expiry', s, _gGs1Logistics),
    for (final s in const [(40, 30), (58, 40)])
      _t('gs1_dm', gs1, 'دواء GS1 DataMatrix', 'GS1 DataMatrix pharma', s, _gGs1Pharma),
    for (final s in const [(40, 30), (50, 30)])
      _t('bakery', food, 'مخبوزات وحلويات', 'Bakery', s, _gBakery),
  ]);

  /// Distinct sizes, e.g. `50×30`, ordered by width then height.
  static List<String> get sizes {
    final out = <(int, int)>{for (final t in all) (t.width ~/ 100, t.height ~/ 100)}.toList()
      ..sort((a, b) => a.$1 != b.$1 ? a.$1.compareTo(b.$1) : a.$2.compareTo(b.$2));
    return [for (final s in out) '${s.$1}×${s.$2}'];
  }

  static String sizeOf(LabelTemplate t) => '${t.width ~/ 100}×${t.height ~/ 100}';

  /// Templates matching every word of [query] (Arabic letters folded:
  /// hamza forms, ta marbuta, alef maqsura, diacritics), [size] (`50×30`)
  /// and [category] key.
  static List<LabelTemplate> search(String query, {String? size, String? category}) {
    final words = _fold(query).split(' ').where((w) => w.isNotEmpty).toList();
    return [
      for (final t in all)
        if ((size == null || sizeOf(t) == size) &&
            (category == null || t.category.key == category) &&
            words.every(_haystack(t).contains))
          t,
    ];
  }

  static String _haystack(LabelTemplate t) => _fold(
    '${t.nameAr} ${t.nameEn} ${t.category.nameAr} ${t.category.nameEn} '
    '${_tags[t.id.substring(2, t.id.lastIndexOf('_'))] ?? ''} ${sizeOf(t)}',
  );

  static String _fold(String s) => s
      .toLowerCase()
      .replaceAll(RegExp('[\u064B-\u0652\u0640]'), '')
      .replaceAll(RegExp('[أإآ]'), 'ا')
      .replaceAll('ة', 'ه')
      .replaceAll('ى', 'ي')
      .replaceAll('x', '×')
      .trim();

  static LabelTemplate? byId(String id) {
    for (final t in all) {
      if (t.id == id) return t;
    }
    return null;
  }

  static LabelTemplate _t(
    String key,
    TemplateCategory c,
    String ar,
    String en,
    (int, int) mm,
    void Function(RelativeLayout) layout,
  ) => LabelTemplate(
    id: 'g_${key}_${mm.$1}x${mm.$2}',
    category: c,
    nameAr: ar,
    nameEn: en,
    width: mm.$1 * hmmPerMm,
    height: mm.$2 * hmmPerMm,
    layout: layout,
  );
}

/// A built-in template by id from the catalog or the gallery.
LabelTemplate? builtInTemplate(String id) => TemplateCatalog.byId(id) ?? TemplateGallery.byId(id);
