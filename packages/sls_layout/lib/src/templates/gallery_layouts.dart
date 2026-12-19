part of 'template_gallery.dart';

// Layout recipes of the Arabic gallery. Right-to-left: Arabic text is
// marked RTL and starts at the right edge; the main column sits on the
// right, numbers and codes on the left. Field names follow the product
// library (`name_ar`, `price`, `barcode`, `sku`, `unit`, `expiry`) plus
// `prod_date`, `batch`, `gs1`, `weight`, `unit_price`, `total`.

const _r = TextDir.rtl;
const _c = TextAlignment.center;
const _gs1Sample = '(01)06281007031233(17)271231(10)L2401';

bool _tall(RelativeLayout l) => l.height > l.width * 1.1;

void _gPrice(RelativeLayout l) {
  l.border();
  l.text(0.03, 0.02, 0.94, 0.24, 'اسم المنتج', field: 'name_ar', align: _c, dir: _r);
  l.text(0.03, 0.28, 0.94, 0.44, '0.00', field: 'price', format: 'price:2', bold: true, align: _c);
  l.text(0.03, 0.74, 0.94, 0.22, 'ر.س / حبة', field: 'unit', format: 'prefix:ر.س / ', align: _c, dir: _r, scale: 0.8);
}

void _gFood(RelativeLayout l) {
  l.text(0, 0, 1, 0.18, 'اسم المنتج', field: 'name_ar', bold: true, dir: _r);
  l.text(0.45, 0.2, 0.55, 0.13, 'تاريخ الإنتاج: 2026-12-16', field: 'prod_date', format: 'prefix:الإنتاج: ', dir: _r, scale: 0.9, fit: true);
  l.text(0.45, 0.34, 0.55, 0.13, 'تاريخ الانتهاء: 2027-06-30', field: 'expiry', format: 'prefix:الانتهاء: ', bold: true, dir: _r, scale: 0.9, fit: true);
  l.text(0.45, 0.48, 0.55, 0.12, 'التشغيلة: L2401', field: 'batch', format: 'prefix:التشغيلة: ', dir: _r, scale: 0.85, fit: true);
  l.text(0, 0.2, 0.42, 0.4, '0.00', field: 'price', format: 'currency:SAR:2:ar', bold: true, align: _c);
  l.barcode(0.05, 0.64, 0.9, 0.36);
}

void _gPharmacy(RelativeLayout l) {
  l.border(radius: 0);
  l.text(0.03, 0.02, 0.94, 0.17, 'اسم الدواء', field: 'name_ar', bold: true, dir: _r);
  l.text(0.03, 0.2, 0.94, 0.15, 'المريض: الاسم', field: 'patient', format: 'prefix:المريض: ', dir: _r, scale: 0.9, fit: true);
  l.text(0.03, 0.36, 0.94, 0.2, 'الجرعة: حبة كل ٨ ساعات', field: 'dose', format: 'prefix:الجرعة: ', bold: true, dir: _r, fit: true);
  l.text(0.03, 0.58, 0.94, 0.14, 'بعد الأكل', field: 'notes', dir: _r, scale: 0.9);
  l.hLine(0.75);
  l.text(0.4, 0.78, 0.57, 0.18, 'التاريخ: 2026-12-18', field: r'$today', format: 'prefix:التاريخ: ', dir: _r, scale: 0.8, fit: true);
  l.text(0.03, 0.78, 0.36, 0.18, 'الصيدلي', field: 'pharmacist', dir: _r, scale: 0.8);
}

void _gShelf(RelativeLayout l) {
  l.text(0.42, 0, 0.58, 0.48, 'اسم المنتج', field: 'name_ar', bold: true, dir: _r, fit: true);
  l.text(0.42, 0.5, 0.58, 0.2, 'SKU-1001', field: 'sku', dir: _r, scale: 0.85);
  l.barcode(0.42, 0.72, 0.58, 0.28, showText: false);
  l.box(0, 0, 0.4, 1);
  l.text(0.02, 0.1, 0.36, 0.55, '0.00', field: 'price', format: 'price:2', bold: true, align: _c, fit: true);
  l.text(0.02, 0.68, 0.36, 0.24, 'ر.س', align: _c, dir: _r, scale: 0.8);
}

void _gShipping(RelativeLayout l) {
  l.border(radius: 0, stroke: 40);
  l.text(0.03, 0.01, 0.94, 0.07, 'إلى: المستلم', field: 'recipient', format: 'prefix:إلى: ', bold: true, dir: _r);
  l.text(0.03, 0.09, 0.94, 0.06, 'المدينة - الحي - الشارع', field: 'recipient_address', dir: _r);
  l.text(0.03, 0.16, 0.94, 0.06, '05xxxxxxxx', field: 'phone', dir: _r);
  l.hLine(0.24, stroke: 40);
  l.text(0.03, 0.26, 0.94, 0.06, 'من: المرسل', field: 'sender', format: 'prefix:من: ', dir: _r, scale: 0.9);
  l.text(0.03, 0.33, 0.94, 0.08, 'الرياض', field: 'city', bold: true, align: _c, dir: _r);
  l.barcode(0.05, 0.44, 0.9, 0.22, symbology: BarcodeSymbology.code128, sample: 'SHP000123', field: 'tracking');
  l.qr(0.36, 0.7, 0.28, sample: 'SHP000123', field: 'tracking');
}

void _gAsset(RelativeLayout l) {
  l.text(0.36, 0, 0.64, 0.3, 'اسم الجهة', field: 'org', bold: true, dir: _r);
  l.text(0.36, 0.32, 0.64, 0.22, 'أصل رقم', align: TextAlignment.start, dir: _r, scale: 0.85);
  l.text(0.36, 0.56, 0.64, 0.24, 'AST-00125', field: 'asset_no', bold: true);
  l.text(0.36, 0.82, 0.64, 0.18, 'يُمنع نزع الملصق', dir: _r, scale: 0.75);
  l.qr(0, 0.05, 0.33, sample: 'AST-00125', field: 'asset_no');
}

void _gScale(RelativeLayout l) {
  l.text(0, 0, 1, 0.17, 'اسم الصنف', field: 'name_ar', bold: true, dir: _r);
  l.text(0.52, 0.19, 0.48, 0.13, 'الوزن: 1.250 كجم', field: 'weight', format: 'prefix:الوزن: |suffix: كجم', dir: _r, scale: 0.9, fit: true);
  l.text(0.52, 0.33, 0.48, 0.13, 'سعر الكيلو: 39.99', field: 'unit_price', format: 'prefix:سعر الكيلو: ', dir: _r, scale: 0.9, fit: true);
  l.text(0.52, 0.47, 0.48, 0.12, 'الانتهاء: 2026-12-25', field: 'expiry', format: 'prefix:الانتهاء: ', dir: _r, scale: 0.85, fit: true);
  l.text(0, 0.19, 0.5, 0.18, 'المبلغ', align: _c, dir: _r, scale: 0.8);
  l.text(0, 0.36, 0.5, 0.24, '49.99 ر.س', field: 'total', bold: true, align: _c, dir: _r, fit: true);
  l.barcode(0.05, 0.63, 0.9, 0.37, sample: '2112345012506');
}

void _gJewelry(RelativeLayout l) {
  // Tail tag: the right half wraps around the item, the left half shows.
  l.text(0.52, 0, 0.48, 0.5, 'خاتم ذهب', field: 'name_ar', bold: true, dir: _r);
  l.text(0.52, 0.52, 0.48, 0.46, 'عيار 21', field: 'karat', format: 'prefix:عيار ', dir: _r);
  l.text(0, 0, 0.48, 0.5, '4.35 جم', field: 'weight_g', format: 'suffix: جم', bold: true, dir: _r);
  l.barcode(0, 0.52, 0.48, 0.48, symbology: BarcodeSymbology.code128, sample: 'J-0451', field: 'sku', showText: false);
}

void _gClothing(RelativeLayout l) {
  if (_tall(l)) {
    l.text(0, 0, 1, 0.12, 'اسم المتجر', field: 'brand', bold: true, align: _c, dir: _r);
    l.text(0, 0.14, 1, 0.26, 'M', field: 'size', bold: true, align: _c);
    l.text(0, 0.42, 1, 0.1, 'المقاس', align: _c, dir: _r, scale: 0.8);
    l.text(0, 0.53, 1, 0.1, 'اللون: أسود', field: 'color', format: 'prefix:اللون: ', align: _c, dir: _r);
    l.text(0, 0.64, 1, 0.12, '0.00', field: 'price', format: 'currency:SAR:2:ar', bold: true, align: _c);
    l.barcode(0.05, 0.78, 0.9, 0.22);
  } else {
    l.text(0.3, 0, 0.7, 0.3, 'اسم المنتج', field: 'name_ar', bold: true, dir: _r);
    l.text(0.3, 0.32, 0.7, 0.22, 'اللون: أسود', field: 'color', format: 'prefix:اللون: ', dir: _r);
    l.box(0, 0, 0.27, 0.56);
    l.text(0.01, 0.04, 0.25, 0.48, 'M', field: 'size', bold: true, align: _c);
    l.barcode(0, 0.6, 0.6, 0.4, showText: false);
    l.text(0.62, 0.62, 0.38, 0.36, '0.00', field: 'price', format: 'price:2', bold: true, align: _c);
  }
}

void _gMenu(RelativeLayout l) {
  l.text(0, 0, 1, 0.14, 'اسم المطعم', field: 'store', bold: true, align: _c, dir: _r);
  l.qr(0.2, 0.16, 0.6, sample: 'https://example.com/menu', field: 'menu_url');
  l.text(0, 0.8, 1, 0.1, 'امسح الرمز لعرض القائمة', align: _c, dir: _r);
  l.text(0, 0.9, 1, 0.1, 'رقم الطاولة 7', field: 'table', format: 'prefix:رقم الطاولة ', align: _c, dir: _r, scale: 0.85);
}

void _gGs1Logistics(RelativeLayout l) {
  l.text(0.35, 0, 0.65, 0.16, 'اسم المنتج', field: 'name_ar', bold: true, dir: _r);
  l.text(0.35, 0.17, 0.65, 0.12, 'التشغيلة: L2401', field: 'batch', format: 'prefix:التشغيلة: ', dir: _r, scale: 0.9);
  l.text(0, 0, 0.33, 0.14, 'الانتهاء', align: _c, dir: _r, scale: 0.8);
  l.text(0, 0.14, 0.33, 0.15, '2027-12-31', field: 'expiry', bold: true, align: _c, fit: true);
  l.barcode(0.02, 0.33, 0.96, 0.67, symbology: BarcodeSymbology.gs1128, sample: _gs1Sample, field: 'gs1');
}

void _gGs1Pharma(RelativeLayout l) {
  // Codes are fitted to the column width (fit: true) so GTIN-14 and the
  // expiry date always print whole, never cut with «…».
  l.qr(0, 0.05, 0.38, sample: '(01)06281007031233(17)271231(10)L2401(21)S1001', field: 'gs1', symbology: MatrixSymbology.gs1DataMatrix);
  l.text(0.41, 0, 0.59, 0.22, 'اسم الدواء', field: 'name_ar', bold: true, dir: _r);
  l.text(0.41, 0.24, 0.59, 0.17, 'GTIN 06281007031233', field: 'barcode', format: 'gtin14|prefix:GTIN ', scale: 0.8, fit: true);
  l.text(0.41, 0.42, 0.59, 0.17, 'EXP 2027-12-31', field: 'expiry', format: 'prefix:EXP ', scale: 0.85, fit: true);
  l.text(0.41, 0.6, 0.59, 0.17, 'LOT L2401', field: 'batch', format: 'prefix:LOT ', scale: 0.85, fit: true);
  l.text(0.41, 0.78, 0.59, 0.17, 'SN S1001', field: 'serial', format: 'prefix:SN ', scale: 0.85, fit: true);
}

void _gBakery(RelativeLayout l) {
  l.border();
  l.text(0.03, 0.02, 0.94, 0.22, 'اسم الصنف', field: 'name_ar', bold: true, align: _c, dir: _r);
  l.text(0.03, 0.26, 0.94, 0.16, 'يُصنع: اليوم', field: r'$today', format: 'prefix:صُنع: ', align: _c, dir: _r, scale: 0.9);
  l.text(0.03, 0.43, 0.94, 0.16, 'يُستهلك قبل: 3 أيام', field: 'expiry', format: 'prefix:يُستهلك قبل: ', bold: true, align: _c, dir: _r, scale: 0.9);
  l.text(0.03, 0.62, 0.94, 0.3, '0.00', field: 'price', format: 'currency:SAR:2:ar', bold: true, align: _c);
}
