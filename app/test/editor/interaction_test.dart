import 'package:flutter_test/flutter_test.dart';
import 'package:sls_app/features/editor/domain/interaction.dart';
import 'package:sls_core/sls_core.dart';
import 'package:sls_layout/sls_layout.dart';

RectElement r(String id, Frame f, {int z = 0, bool visible = true}) =>
    RectElement(ElementCommon(id: id, frame: f, zIndex: z, visible: visible));

void main() {
  const f = Frame(x: 0, y: 0, width: 1000, height: 500);
  test('hit test is rotation aware and returns topmost visible', () {
    final doc = LabelDocument(
      id: 'd',
      name: 'n',
      canvas: const LabelCanvas(width: 5000, height: 5000),
      elements: [
        r('bottom', f),
        r('top', f, z: 1),
        r('hidden', f, z: 2, visible: false),
        r('rot', const Frame(x: 2000, y: 2000, width: 1000, height: 100, rotation: 90), z: 3),
      ],
    );
    expect(hitTest(doc, 500, 250)?.id, 'top');
    expect(hitTest(doc, 4000, 4000), isNull);
    // rotated 90°: now tall and thin around centre (2500, 2050)
    expect(hitTest(doc, 2500, 2450)?.id, 'rot');
    expect(hitTest(doc, 2900, 2050), isNull);
  });
  test('line hit uses stroke/tolerance', () {
    final line = LineElement(
      const ElementCommon(id: 'l', frame: Frame(x: 0, y: 100, width: 1000, height: 0)),
    );
    expect(hitsElement(line, 500, 105), isTrue);
    expect(hitsElement(line, 500, 200), isFalse);
    expect(hitsElement(line, 500, 200, tolerance: 120), isTrue);
  });
  test('resizeRotated keeps the opposite corner fixed in world space', () {
    const start = Frame(x: 1000, y: 1000, width: 1000, height: 500, rotation: 30);
    final anchorBefore = localToWorld(start, start.left.toDouble(), start.top.toDouble());
    final out = resizeRotated(start, ResizeHandle.bottomRight, 200, 150);
    final anchorAfter = localToWorld(out, out.left.toDouble(), out.top.toDouble());
    expect(anchorAfter.$1, closeTo(anchorBefore.$1, 2));
    expect(anchorAfter.$2, closeTo(anchorBefore.$2, 2));
    expect(out.width, greaterThan(start.width));
    expect(out.rotation, 30);
  });
  test('unrotated resize delegates to resizeFrame', () {
    expect(
      resizeRotated(f, ResizeHandle.right, 100, 0),
      const Frame(x: 0, y: 0, width: 1100, height: 500),
    );
  });
  test('angleTo measures clockwise from up and snaps', () {
    expect(angleTo(f, 500, -1000), closeTo(0, 0.001));
    expect(angleTo(f, 2000, 250), closeTo(90, 0.001));
    expect(angleTo(f, 500, 2000), closeTo(180, 0.001));
    expect(angleTo(f, 1400, -600, step: 15), 45);
  });
}
