import 'package:sls_core/sls_core.dart';

ElementCommon common(
  String id, {
  int x = 100,
  int y = 100,
  int w = 1000,
  int h = 500,
  int z = 0,
  String? group,
  DataBinding? binding,
}) => ElementCommon(
  id: id,
  frame: Frame(x: x, y: y, width: w, height: h),
  zIndex: z,
  groupId: group,
  binding: binding,
);

LabelDocument sampleDoc() => LabelDocument(
  id: 'doc1',
  name: 'ملصق تجريبي',
  canvas: const LabelCanvas(width: 5000, height: 2500),
  groups: const [ElementGroup(id: 'g1', name: 'header')],
  elements: [
    TextElement(common('t1', group: 'g1'), text: 'حليب المراعي ١ لتر'),
    TextElement(
      common(
        't2',
        y: 700,
        z: 2,
        binding: const DataBinding(field: 'price', format: 'price:2'),
      ),
      text: '0.00',
    ),
    BarcodeElement(
      common('b1', y: 1300, w: 3000, h: 900, z: 1),
      symbology: BarcodeSymbology.ean13,
      data: '6281007031233',
    ),
    QrElement(common('q1', x: 3800, y: 1300, w: 900, h: 900), data: 'https://example.com/p/1'),
    RectElement(common('r1', x: 0, y: 0, w: 5000, h: 2500, z: -1), cornerRadius: 200),
    EllipseElement(common('e1', x: 4200, y: 100, w: 500, h: 500, group: 'g1')),
    const LineElement(
      ElementCommon(id: 'l1', frame: Frame(x: 100, y: 1200, width: 4800, height: 0)),
    ),
  ],
  meta: const {'templateId': 'price_50x25'},
);
