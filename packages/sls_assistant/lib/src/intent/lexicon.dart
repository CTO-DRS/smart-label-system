import 'package:sls_core/sls_core.dart';

import 'intent.dart';

/// Vocabulary of the offline parser. Keys are normalized (see
/// `ArabicNormalizer`: أ/إ/آ → ا, ة → ه, ى → ي) and lower-case.
const Map<String, int> numberWords = {
  'واحد': 1, 'اثنين': 2, 'ثلاث': 3, 'ثلاثه': 3, 'اربع': 4, 'اربعه': 4, 'خمس': 5, 'خمسه': 5, //
  'سته': 6, 'عشر': 10, 'عشره': 10, 'عشرين': 20, 'خمسين': 50, 'مئه': 100, 'ميه': 100, 'مائه': 100, //
  'مية': 100, 'الف': 1000, 'one': 1, 'two': 2, 'three': 3, 'five': 5, 'ten': 10,
  'twenty': 20,
  'fifty': 50, 'hundred': 100,
};

const Map<String, IntentAction> actionWords = {
  'اطبع': IntentAction.print,
  'طباعه': IntentAction.print,
  'print': IntentAction.print,
  'اطبعلي': IntentAction.print,
  'صمم': IntentAction.create,
  'انشئ': IntentAction.create,
  'اعمل': IntentAction.create,
  'سوي': IntentAction.create,
  'جهز': IntentAction.create,
  'تصميم': IntentAction.create,
  'create': IntentAction.create,
  'design': IntentAction.create,
  'make': IntentAction.create,
  'new': IntentAction.create,
  'جديد': IntentAction.create,
  'استورد': IntentAction.import,
  'import': IntentAction.import,
  'راجع': IntentAction.review,
  'افحص': IntentAction.review,
  'تحقق': IntentAction.review,
  'check': IntentAction.review,
  'review': IntentAction.review,
};

const Map<String, ContentKind> contentWords = {
  'اسم': ContentKind.name,
  'name': ContentKind.name,
  'سعر': ContentKind.price,
  'price': ContentKind.price,
  'باركود': ContentKind.barcode,
  'barcode': ContentKind.barcode,
  'qr': ContentKind.qr,
  'كيوار': ContentKind.qr,
  'انتهاء': ContentKind.expiry,
  'صلاحيه': ContentKind.expiry,
  'expiry': ContentKind.expiry,
  'انتاج': ContentKind.production,
  'تسلسلي': ContentKind.serial,
  'تسلسل': ContentKind.serial,
  'serial': ContentKind.serial,
  'sku': ContentKind.sku,
  'وحده': ContentKind.unit,
  'unit': ContentKind.unit,
};

/// Multi-word phrases (checked on the whole sentence).
const Map<String, ContentKind> phraseContents = {
  'كيو ار': ContentKind.qr,
  'رمز الاستجابه': ContentKind.qr,
  'رمز استجابه': ContentKind.qr,
  'رقم الصنف': ContentKind.sku,
  'كود الصنف': ContentKind.sku,
  'تاريخ اليوم': ContentKind.today,
  'الاسم الانجليزي': ContentKind.nameEn,
  'english name': ContentKind.nameEn,
  'رقم تسلسلي': ContentKind.serial,
};

const Map<String, BarcodeSymbology> symbologyWords = {
  'ean13': BarcodeSymbology.ean13,
  'ean-13': BarcodeSymbology.ean13,
  'ean': BarcodeSymbology.ean13,
  'ean8': BarcodeSymbology.ean8,
  'ean-8': BarcodeSymbology.ean8,
  'upc': BarcodeSymbology.upca,
  'upca': BarcodeSymbology.upca,
  '128': BarcodeSymbology.code128,
  'code128': BarcodeSymbology.code128,
  '39': BarcodeSymbology.code39,
  'code39': BarcodeSymbology.code39,
};

const Map<String, DataSourceKind> sourceWords = {
  'اكسل': DataSourceKind.xlsx,
  'excel': DataSourceKind.xlsx,
  'xlsx': DataSourceKind.xlsx,
  'csv': DataSourceKind.csv,
  'json': DataSourceKind.json,
  'ملف': DataSourceKind.anyFile,
  'file': DataSourceKind.anyFile,
  'جدول': DataSourceKind.anyFile,
};

const Map<String, String> currencyWords = {
  'ريال': 'SAR',
  'sar': 'SAR',
  'ر.س': 'SAR',
  'يمني': 'YER',
  'yer': 'YER',
  'درهم': 'AED',
  'دولار': 'USD',
  'usd': 'USD',
};

const Set<String> fillerWords = {
  'من',
  'في',
  'على',
  'الى',
  'مع',
  'و',
  'فيه',
  'فيها',
  'لكل',
  'كل',
  'بمقاس',
  'مقاس',
  'حجم',
  'بحجم',
  'لي',
  'ابغى',
  'ابي',
  'اريد',
  'لو',
  'سمحت',
  'ملصق',
  'ملصقات',
  'label',
  'labels',
  'a',
  'an',
  'the',
  'with',
  'and',
  'of',
  'from',
  'for',
  'each',
  'size',
  'please',
  'مم',
  'ملم',
  'mm',
  'سم',
  'cm',
  'منتج',
  'منتجات',
  'تاريخ',
  'رمز',
  'كود',
  'code',
  'by',
  'per',
  'حسب',
  'كميه',
  'quantity',
  'date',
  'بيانات',
  'data',
  'المنتج',
  'هذا',
  'هذه',
  'بسعر',
  'ثم',
  'بعدين',
  'نسخه',
  'نسخ',
  'copies',
  'copy',
  'me',
  'to',
  'in',
  'on',
  'رقم',
  'شريطي',
  'خط',
  'عربي',
  'tag',
  'sticker',
};

/// Strips attached Arabic particles: و (and), ب (with), ل (for), ال (the),
/// and combinations (والسعر → سعر, بالباركود → باركود).
String stripPrefixes(String w) {
  if (contentWords.containsKey(w) || actionWords.containsKey(w) || sourceWords.containsKey(w)) {
    return w;
  }
  for (final p in const ['وبال', 'وال', 'بال', 'لل', 'ال', 'و', 'ب', 'ل', 'ف']) {
    if (w.startsWith(p) && w.length > p.length + 1) {
      final s = w.substring(p.length);
      final s2 = s.startsWith('ال') && s.length > 3 ? s.substring(2) : s;
      for (final c in [s, s2]) {
        if (contentWords.containsKey(c) ||
            actionWords.containsKey(c) ||
            sourceWords.containsKey(c) ||
            symbologyWords.containsKey(c) ||
            currencyWords.containsKey(c) ||
            c == 'هجري' ||
            fillerWords.contains(c)) {
          return c;
        }
      }
    }
  }
  return w;
}
