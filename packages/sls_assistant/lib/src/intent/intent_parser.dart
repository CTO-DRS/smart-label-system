import 'package:sls_core/sls_core.dart';

import '../arabic_normalizer.dart';
import 'intent.dart';
import 'lexicon.dart';

/// Rule-based Arabic/English request parser — no network, no model.
/// Examples it understands:
/// - «اطبع 100 ملصق من ملف الاكسل بمقاس 50×25 فيه الاسم والسعر وباركود»
/// - «صمم ملصق سعر 40 في 30 مم مع QR وتاريخ انتهاء هجري، نسختين لكل منتج»
/// - "print 20 labels 58x40 with name, price and code 128 barcode"
abstract final class IntentParser {
  static final RegExp _size = RegExp(
    r'(\d+(?:\.\d+)?)\s*(مم|ملم|mm|سم|cm)?\s*(?:x|×|\*|في|ب)\s*(\d+(?:\.\d+)?)\s*(مم|ملم|mm|سم|cm)?',
  );
  static final RegExp _countRe = RegExp(
    r'(\d+)\s*(ملصق|ملصقات|labels?|سجل|سجلات|منتج|منتجات|صنف|اصناف)',
  );
  static final RegExp _copiesRe = RegExp(r'(\d+)\s*(نسخ|نسخه|copies|copy)');

  static (AssistantIntent, int) parseWithStats(String input) {
    var t = ArabicNormalizer.normalize(input).toLowerCase().replaceAll('٫', '.');
    t = t.replaceAll(RegExp(r'[،,؛;:!؟?()\[\]"]'), ' ');
    // Number words → digits so the regexes see them.
    numberWords.forEach(
      (w, n) => t = t.replaceAllMapped(RegExp('(^| )$w(?= |\$)'), (m) => '${m[1]}$n'),
    );
    double? w, h;
    final sm = _size.firstMatch(t);
    if (sm != null) {
      final cm = (sm.group(2) ?? sm.group(4) ?? '').contains(RegExp('سم|cm'));
      w = double.parse(sm.group(1)!) * (cm ? 10 : 1);
      h = double.parse(sm.group(3)!) * (cm ? 10 : 1);
      t = t.replaceRange(sm.start, sm.end, ' ');
    }
    int? copies;
    var rest = t;
    final cp = _copiesRe.firstMatch(rest);
    if (cp != null) {
      copies = int.parse(cp.group(1)!);
      rest = rest.replaceRange(cp.start, cp.end, ' ');
    } else if (RegExp(r'نسختين|نسختان|two copies').hasMatch(rest)) {
      copies = 2;
      rest = rest.replaceAll(RegExp(r'نسختين|نسختان|two copies'), ' ');
    }
    int? count;
    final cm = _countRe.firstMatch(rest);
    if (cm != null) {
      count = int.parse(cm.group(1)!);
      rest = rest.replaceRange(cm.start, cm.end, ' ');
    } else if (rest.contains('ملصقين')) {
      count = 2;
    }
    final actions = <IntentAction>{};
    final contents = <ContentKind>{};
    BarcodeSymbology? sym;
    DataSourceKind? source;
    String? currency;
    var hijri = false, byQty = false;
    final unknown = <String>[];
    final words = rest.split(' ').where((x) => x.isNotEmpty).toList();
    final total = words.length + (sm != null ? 1 : 0) + (cp != null ? 1 : 0) + (cm != null ? 1 : 0);
    final phrase = ' ${words.join(' ')} ';
    phraseContents.forEach((p, k) {
      if (phrase.contains(' $p ')) contents.add(k);
    });
    if (RegExp(r'حسب (ال)?كميه|by quantity|per quantity').hasMatch(phrase)) byQty = true;
    for (final raw in words) {
      final word = stripPrefixes(raw);
      var known = true;
      if (actionWords[word] case final a?) {
        actions.add(a);
      } else if (contentWords[word] case final k?) {
        contents.add(k);
      } else if (symbologyWords[word] case final s?) {
        sym = s;
        contents.add(ContentKind.barcode);
      } else if (sourceWords[word] case final s?) {
        source = s;
        actions.add(IntentAction.import);
      } else if (currencyWords[word] case final c?) {
        currency = c;
      } else if (word == 'هجري' || word == 'hijri') {
        hijri = true;
      } else if (!fillerWords.contains(word) &&
          !fillerWords.contains(raw) &&
          !RegExp(r'^\d+$').hasMatch(word)) {
        known = phrase.contains(raw) && phraseContents.keys.any((p) => p.split(' ').contains(raw));
      }
      if (!known) unknown.add(raw);
    }
    if (count != null && actions.isEmpty) actions.add(IntentAction.print);
    if ((contents.isNotEmpty || w != null) &&
        !actions.contains(IntentAction.print) &&
        !actions.contains(IntentAction.review)) {
      actions.add(IntentAction.create);
    }
    if (sym != null) contents.add(ContentKind.barcode);
    return (
      AssistantIntent(
        actions: actions,
        widthMm: w,
        heightMm: h,
        count: count,
        copies: copies,
        copiesFromQuantity: byQty,
        contents: contents,
        symbology: sym ?? (contents.contains(ContentKind.barcode) ? BarcodeSymbology.ean13 : null),
        source: source,
        currency: currency,
        hijri: hijri,
        unknownWords: unknown,
      ),
      total,
    );
  }

  static AssistantIntent parse(String input) => parseWithStats(input).$1;
}
