/// Lower-cases, unifies Arabic letter forms (أ إ آ → ا, ة → ه, ى → ي), drops
/// tashkeel/tatweel and turns spaces, `-` and `_` into one `_`.
String normalizeKey(String s) {
  final b = StringBuffer();
  for (final r in s.trim().toLowerCase().runes) {
    if ((r >= 0x064B && r <= 0x065F) || r == 0x0670 || r == 0x0640) continue;
    b.writeCharCode(switch (r) {
      0x0622 || 0x0623 || 0x0625 || 0x0671 => 0x0627,
      0x0629 => 0x0647,
      0x0649 => 0x064A,
      _ => r,
    });
  }
  // Drop the Arabic article from each word: الاسم → اسم.
  return b
      .toString()
      .split(RegExp(r'[\s\-_]+'))
      .where((w) => w.isNotEmpty)
      .map((w) => w.startsWith('ال') && w.length > 3 ? w.substring(2) : w)
      .join('_');
}

/// Synonym groups used to match Arabic/English column headers to the
/// standard field names (`sls_integration` ProductDto / template fields).
const Map<String, List<String>> fieldSynonyms = {
  'name_ar': [
    'name_ar',
    'اسم',
    'اسم_منتج',
    'اسم_صنف',
    'صنف',
    'منتج',
    'name',
    'product',
    'product_name',
    'item',
    'item_name',
    'description',
  ],
  'name_en': ['name_en', 'english_name', 'اسم_انجليزي', 'اسم_بالانجليزي'],
  'price': ['price', 'سعر', 'سعر_بيع', 'unit_price', 'selling_price', 'سعر_وحده'],
  'barcode': ['barcode', 'باركود', 'gtin', 'ean', 'upc', 'رمز_شريطي'],
  'sku': ['sku', 'code', 'item_code', 'كود', 'رمز', 'رقم_صنف', 'رقم_منتج'],
  'unit': ['unit', 'وحده', 'uom'],
  'qty': ['qty', 'quantity', 'كميه', 'عدد', 'copies', 'نسخ'],
  'expiry': ['expiry', 'expiry_date', 'exp', 'انتهاء', 'تاريخ_انتهاء', 'صلاحيه'],
  'production_date': ['production_date', 'mfg', 'انتاج', 'تاريخ_انتاج'],
  'currency': ['currency', 'عمله'],
};

final Map<String, String> _index = {
  for (final e in fieldSynonyms.entries)
    for (final s in e.value) normalizeKey(s): e.key,
};

/// Group key (`price`, `barcode` …) of a field or column name, or `null`.
String? synonymGroupOf(String name) => _index[normalizeKey(name)];
