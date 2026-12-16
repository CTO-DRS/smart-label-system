import 'package:sls_core/sls_core.dart';
import 'package:test/test.dart';

import 'fixtures.dart';

void main() {
  test('frame geometry and union', () {
    const a = Frame(x: 0, y: 0, width: 100, height: 50);
    const b = Frame(x: 200, y: 20, width: 10, height: 100);
    final u = Frame.union([a, b]);
    expect(u, const Frame(x: 0, y: 0, width: 210, height: 120));
    expect(a.centerX, 50);
    expect(a.intersects(b), isFalse);
    expect(a.containsPoint(100, 50), isTrue);
    expect(() => Frame.union([]), throwsArgumentError);
  });
  test('rotation is normalized', () {
    expect(normalizeRotation(-90), 270);
    expect(normalizeRotation(720), 0);
    expect(const Frame(x: 0, y: 0, width: 1, height: 1).copyWith(rotation: 450).rotation, 90);
    expect(() => normalizeRotation(double.nan), throwsArgumentError);
  });
  test('paintOrder sorts by z, stable on ties', () {
    final d = sampleDoc();
    expect(d.paintOrder.map((e) => e.id).toList(), ['r1', 't1', 'q1', 'e1', 'l1', 'b1', 't2']);
    expect(d.maxZ, 2);
    expect(d.minZ, -1);
  });
  test('membersOf, elementById, mapElements', () {
    final d = sampleDoc();
    expect(d.membersOf('g1').map((e) => e.id), ['t1', 'e1']);
    expect(d.elementById('nope'), isNull);
    final d2 = d.mapElements(['t1'], (e) => e.withCommon(locked: true));
    expect(d2.elementById('t1')!.locked, isTrue);
    expect(d.elementById('t1')!.locked, isFalse, reason: 'immutable');
  });
  test('value equality', () {
    expect(sampleDoc(), sampleDoc());
    expect(sampleDoc().hashCode, sampleDoc().hashCode);
    final changed = sampleDoc().mapElements(['t1'], (e) => (e as TextElement).copyWith(text: 'x'));
    expect(changed == sampleDoc(), isFalse);
  });
  test('elements list is unmodifiable', () {
    expect(() => sampleDoc().elements.add(EllipseElement(common('z'))), throwsUnsupportedError);
  });
  test('copyWith on kinds keeps common', () {
    final t = TextElement(common('a'), text: 'x', maxLines: 2);
    expect(t.copyWith(maxLines: () => null).maxLines, isNull);
    expect(t.copyWith(text: 'y').id, 'a');
    final b = BarcodeElement(common('b'), symbology: BarcodeSymbology.code128, data: 'A');
    expect(b.copyWith(showText: false).showText, isFalse);
    final s = ElementStyle.defaults.copyWith(fillColor: () => 0xFF00FF00, bold: true);
    expect(s.fillColor, 0xFF00FF00);
    expect(s.copyWith(fillColor: () => null).fillColor, isNull);
  });
}
