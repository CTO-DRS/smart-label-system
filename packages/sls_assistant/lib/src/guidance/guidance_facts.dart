import 'package:sls_core/sls_core.dart';

import '../products/product_fill.dart';
import '../wizard/barcode_tools.dart';

/// Fact names the guidance rules test. The app fills a `Map<String,
/// Object?>` with these; anything missing is treated as unknown (`null`).
abstract final class Facts {
  static const screen = 'screen';
  static const printers = 'printers'; // int
  static const printerVerified = 'printer.verified'; // bool, default printer
  static const printerLanguage = 'printer.language'; // tspl, zpl, epl2, …
  static const designs = 'designs'; // int
  static const printed = 'printed'; // int, labels ever printed
  static const requiredEmpty = 'fields.requiredEmpty'; // int
  static const barcodeInvalid = 'barcode.invalid'; // bool
  static const barcodeFix = 'barcode.fix'; // String?, corrected value
  static const barcodeReason = 'barcode.reason'; // String?, Arabic text
  static const oversize = 'label.oversize'; // bool
  static const stockSize = 'stock.size'; // "50×25"
  static const dataImported = 'data.imported'; // bool
  static const manualRepeats = 'layout.manualRepeats'; // int
  static const arabicText = 'doc.arabic'; // bool
  static const arabicBitmap = 'arabic.bitmap'; // bool, derived
  static const products = 'products'; // int, library size
  static const keyboard = 'device.keyboard'; // bool, desktop with keys
  static const lastPrinted = 'print.last'; // bool, something to reprint
}

final _arabic = RegExp('[\u0600-\u06FF\u0750-\u077F\uFB50-\uFDFF\uFE70-\uFEFF]');

/// Printer languages without built-in Arabic shaping: Arabic text is sent
/// to them as a bitmap (slower, larger job, still exact).
const bitmapArabicLanguages = {'epl2', 'zpl'};

/// Facts derived from one document and the default printer/stock, for the
/// editor and the home guide. [stockW]/[stockH] are the loaded roll in hmm.
Map<String, Object?> documentFacts(
  LabelDocument doc, {
  String? printerLanguage,
  int? stockW,
  int? stockH,
  Set<String> requiredFields = const {},
  Map<String, Object?> record = const {},
}) {
  final arabic = doc.elements.whereType<TextElement>().any((t) => _arabic.hasMatch(t.text));
  String? fix, reason;
  var invalid = false;
  for (final b in doc.elements.whereType<BarcodeElement>()) {
    final c = checkBarcode(b.symbology, b.data);
    if (!c.ok) {
      invalid = true;
      fix = c.fixed;
      reason = barcodeReasonAr(b.symbology, c.reason!);
      break;
    }
  }
  // Required data fields with no value, plus text boxes marked «مطلوب».
  final empty =
      requiredFields.where((f) => '${record[f] ?? ''}'.trim().isEmpty).length +
      emptyRequired(doc, record: record).length;
  final lang = printerLanguage?.toLowerCase();
  final c = doc.canvas;
  final over = stockW != null && stockH != null && (c.width > stockW || c.height > stockH);
  return {
    Facts.arabicText: arabic,
    Facts.arabicBitmap: arabic && bitmapArabicLanguages.contains(lang),
    Facts.barcodeInvalid: invalid,
    Facts.barcodeFix: fix,
    Facts.barcodeReason: reason,
    Facts.requiredEmpty: empty,
    Facts.oversize: over,
    if (over) Facts.stockSize: '${stockW ~/ 100}×${stockH ~/ 100}',
  };
}

/// Shrinks [doc] proportionally so it fits the stock («صغّر الملصق»):
/// canvas and every frame scale by the same factor; fonts scale too.
LabelDocument shrinkToStock(LabelDocument doc, int stockW, int stockH) {
  final c = doc.canvas;
  final f = [stockW / c.width, stockH / c.height, 1.0].reduce((a, b) => a < b ? a : b);
  if (f >= 1) return doc;
  int s(int v) => (v * f).floor();
  return doc.copyWith(
    canvas: c.copyWith(width: s(c.width), height: s(c.height)),
    elements: [
      for (final e in doc.elements)
        e.withCommon(
          frame: e.frame.copyWith(
            x: s(e.frame.x),
            y: s(e.frame.y),
            width: s(e.frame.width),
            height: s(e.frame.height),
          ),
          style: e.style.copyWith(fontSizePt: (e.style.fontSizePt * f * 2).roundToDouble() / 2),
        ),
    ],
  );
}

/// How many hand-made designs share the most common layout (same canvas
/// size and element kinds). Designs from a template or the wizard don't
/// count. Three or more suggests saving a template.
int manualRepeatCount(Iterable<LabelDocument> docs) {
  final counts = <String, int>{};
  for (final d in docs) {
    final m = d.meta;
    if (m.containsKey('templateId') || m.containsKey('generatedBy')) continue;
    if (m.containsKey('userTemplateId') || d.elements.isEmpty) continue;
    final kinds = [for (final e in d.elements) e.runtimeType.toString()]..sort();
    final sig = '${d.canvas.width}x${d.canvas.height}:${kinds.join(',')}';
    counts[sig] = (counts[sig] ?? 0) + 1;
  }
  return counts.values.fold(0, (a, b) => a > b ? a : b);
}
