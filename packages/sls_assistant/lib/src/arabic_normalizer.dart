/// Phase 1 STUB of the Arabic assistant: only text normalization exists.
/// Intent parsing and design generation are Phase 3 work.
abstract final class ArabicNormalizer {
  static final RegExp _tashkeel = RegExp('[\u064B-\u065F\u0670\u06D6-\u06ED]');

  /// Removes diacritics and tatweel, unifies alef/yaa/taa-marbuta forms and
  /// converts Arabic-Indic digits to ASCII, for matching user input.
  static String normalize(String input) {
    final b = StringBuffer();
    for (final r in input.replaceAll(_tashkeel, '').replaceAll('\u0640', '').runes) {
      switch (r) {
        case 0x0622 || 0x0623 || 0x0625 || 0x0671:
          b.writeCharCode(0x0627); // ا
        case 0x0649:
          b.writeCharCode(0x064A); // ى -> ي
        case 0x0629:
          b.writeCharCode(0x0647); // ة -> ه
        case >= 0x0660 && <= 0x0669:
          b.writeCharCode(0x30 + r - 0x0660);
        case >= 0x06F0 && <= 0x06F9:
          b.writeCharCode(0x30 + r - 0x06F0);
        default:
          b.writeCharCode(r);
      }
    }
    return b.toString().replaceAll(RegExp(r'\s+'), ' ').trim();
  }
}
