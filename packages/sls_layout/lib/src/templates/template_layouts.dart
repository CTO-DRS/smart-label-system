part of 'template_catalog.dart';

// Layout recipes for the built-in templates (one per category), split out
// of template_catalog.dart to keep files small.

bool _wide(RelativeLayout l) => l.width >= l.height * 1.8;

void _product(RelativeLayout l) {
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

void _price(RelativeLayout l) {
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

void _inventory(RelativeLayout l) {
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

void _barcode(RelativeLayout l) {
  l.barcode(0.03, 0.05, 0.94, 0.7);
  l.text(0, 0.78, 1, 0.22, 'اسم المنتج', field: 'name_ar', align: TextAlignment.center);
}

void _shipping(RelativeLayout l) {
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

void _shelf(RelativeLayout l) {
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
    l.text(0.6, 0.7, 0.38, 0.22, 'ر.س', field: 'currency', align: TextAlignment.center, scale: 0.8);
  } else {
    l.text(0, 0, 1, 0.22, 'اسم المنتج', field: 'name_ar', bold: true, align: TextAlignment.center);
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
