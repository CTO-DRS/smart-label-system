import 'package:sls_core/sls_core.dart';
import 'package:sls_layout/sls_layout.dart';

import '../advisor/design_advisor.dart';
import 'intent.dart';

/// Builds a bound label design from an [AssistantIntent], offline. Content
/// blocks are stacked top to bottom with fixed weights; a QR code takes a
/// square column on the end side. Field names follow the standard product
/// fields (`name_ar`, `price`, `barcode`, `expiry` …) so imported data maps
/// automatically. The result is passed through the advisor's auto-fixes.
abstract final class DesignGenerator {
  static const defaultSize = (50.0, 25.0);

  static LabelDocument generate(AssistantIntent intent, {required String id, DateTime? now}) {
    final wMm = (intent.widthMm ?? defaultSize.$1).clamp(10.0, 104.0);
    final hMm = (intent.heightMm ?? defaultSize.$2).clamp(10.0, 279.0);
    final w = (wMm * 100).round(), h = (hMm * 100).round();
    final kinds = intent.contents.isEmpty
        ? {ContentKind.name, ContentKind.price, ContentKind.barcode}
        : intent.contents;
    final l = RelativeLayout(w, h);
    final qr = kinds.contains(ContentKind.qr);
    final colW = qr ? (h / w * 0.85).clamp(0.25, 0.45) : 0.0;
    final textW = 1 - colW - (qr ? 0.04 : 0);
    final blocks = <(ContentKind, double)>[
      for (final k in const [
        (ContentKind.name, 0.24),
        (ContentKind.nameEn, 0.16),
        (ContentKind.price, 0.22),
        (ContentKind.sku, 0.13),
        (ContentKind.unit, 0.12),
        (ContentKind.production, 0.13),
        (ContentKind.expiry, 0.13),
        (ContentKind.today, 0.12),
        (ContentKind.serial, 0.12),
        (ContentKind.barcode, 0.42),
      ])
        if (kinds.contains(k.$1)) k,
    ];
    final total = blocks.fold(0.0, (a, b) => a + b.$2);
    var y = 0.0;
    final cur = intent.currency ?? 'SAR';
    final date = intent.hijri ? 'hijri:yyyy/MM/dd' : 'date:yyyy/MM/dd';
    for (final (k, weight) in blocks) {
      final bh = weight / total * 0.98;
      switch (k) {
        case ContentKind.name:
          l.text(0, y, textW, bh, 'اسم المنتج', field: 'name_ar', bold: true);
        case ContentKind.nameEn:
          l.text(0, y, textW, bh, 'Product name', field: 'name_en');
        case ContentKind.price:
          l.text(
            0,
            y,
            textW,
            bh,
            '12.50 ر.س',
            field: 'price',
            format: 'currency:$cur:2:ar',
            bold: true,
          );
        case ContentKind.sku:
          l.text(0, y, textW, bh, 'SKU', field: 'sku');
        case ContentKind.unit:
          l.text(0, y, textW, bh, 'حبة', field: 'unit');
        case ContentKind.production:
          l.text(
            0,
            y,
            textW,
            bh,
            'إنتاج',
            field: 'production_date',
            format: '$date|prefix:إنتاج: ',
          );
        case ContentKind.expiry:
          l.text(0, y, textW, bh, 'انتهاء', field: 'expiry', format: '$date|prefix:انتهاء: ');
        case ContentKind.today:
          l.text(0, y, textW, bh, 'التاريخ', field: r'$today', format: date);
        case ContentKind.serial:
          l.text(0, y, textW, bh, 'SN000001', field: r'$seq', format: 'pad:6|prefix:SN');
        case ContentKind.barcode:
          final s = intent.symbology ?? BarcodeSymbology.ean13;
          l.barcode(0, y, textW, bh, symbology: s, sample: _sample(s));
        case ContentKind.qr:
          break;
      }
      y += weight / total;
    }
    if (qr) l.qr(1 - colW, 0.05, colW, field: 'barcode', sample: 'https://example.com');
    final doc = LabelDocument(
      id: id,
      name: 'تصميم المساعد ${wMm.toStringAsFixed(0)}×${hMm.toStringAsFixed(0)}',
      canvas: LabelCanvas(width: w, height: h),
      elements: l.build(),
      meta: const {'generatedBy': 'assistant'},
    );
    return DesignAdvisor.applyAll(doc, now: now);
  }

  static String _sample(BarcodeSymbology s) => switch (s) {
    BarcodeSymbology.ean13 => '6281007031233',
    BarcodeSymbology.ean8 => '96385074',
    BarcodeSymbology.upca => '036000291452',
    _ => 'SKU-1001',
  };
}
