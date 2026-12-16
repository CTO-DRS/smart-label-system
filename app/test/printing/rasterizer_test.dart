import 'package:flutter_test/flutter_test.dart';
import 'package:sls_app/features/printing/application/flutter_rasterizer.dart';
import 'package:sls_core/sls_core.dart';
import 'package:sls_printing/sls_printing.dart';

LabelDocument _doc(List<LabelElement> e) => LabelDocument(
  id: 'd',
  name: 'n',
  canvas: const LabelCanvas(width: 5000, height: 2500),
  elements: e,
);

ElementCommon _c(String id, int x, int y, int w, int h) => ElementCommon(
  id: id,
  frame: Frame(x: x, y: y, width: w, height: h),
);

/// Run lengths along one row of [b].
List<int> _runs(MonoBitmap b, int y) {
  final out = <int>[];
  var cur = b.getPixel(0, y), n = 0;
  for (var x = 0; x < b.width; x++) {
    if (b.getPixel(x, y) == cur) {
      n++;
    } else {
      out.add(n);
      cur = !cur;
      n = 1;
    }
  }
  out.add(n);
  return out;
}

void main() {
  testWidgets('label renders at printer size; only requested elements are drawn', (t) async {
    final doc = _doc([
      RectElement(_c('r', 500, 500, 1000, 1000), cornerRadius: 0),
      EllipseElement(_c('e', 3000, 500, 1000, 1000)),
    ]);
    final r = FlutterLabelRasterizer();
    final all = (await t.runAsync(() => r.rasterize(doc, dpi: 203)))!;
    expect((all.width, all.height), (400, 200));
    final onlyE = (await t.runAsync(() => r.rasterize(doc, dpi: 203, only: {'e'})))!;
    expect(onlyE.blackBounds()!.$1, greaterThanOrEqualTo(230));
    expect(all.blackCount, greaterThan(onlyE.blackCount));
  });

  testWidgets('bitmap bar codes have whole-dot modules and decode to the same runs', (t) async {
    final doc = _doc([
      BarcodeElement(
        _c('b', 300, 300, 4000, 1200),
        symbology: BarcodeSymbology.ean13,
        data: '590123412345',
        showText: false,
      ),
    ]);
    final bmp = (await t.runAsync(() => FlutterLabelRasterizer().rasterize(doc, dpi: 203)))!;
    final row = _runs(bmp, 100);
    final sym = encodeLinear(BarcodeSymbology.ean13, '590123412345');
    // 40 mm = 315 dots -> 3 dots per module for 95 modules.
    final bars = row.sublist(1, row.length - 1); // drop the white margins
    expect(bars.length, sym.runs.length);
    for (var i = 0; i < bars.length; i++) {
      expect(bars[i], sym.runs[i] * 3, reason: 'run $i');
    }
  });

  testWidgets('QR renders with whole-dot modules (finder = 7 modules)', (t) async {
    final doc = _doc([QrElement(_c('q', 500, 300, 1500, 1500), data: 'https://example.com')]);
    final bmp = (await t.runAsync(() => FlutterLabelRasterizer().rasterize(doc, dpi: 203)))!;
    final b = bmp.blackBounds()!;
    final sym = encodeQr('https://example.com', QrErrorCorrection.m);
    final module = b.$3 ~/ sym.size;
    expect(b.$3, module * sym.size);
    expect(_runs(bmp, b.$2 + module ~/ 2).where((r) => r > 0).toList()[1], 7 * module);
  });
}
