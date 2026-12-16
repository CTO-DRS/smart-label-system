import 'package:sls_core/sls_core.dart';
import 'package:sls_layout/sls_layout.dart';
import 'package:test/test.dart';

void main() {
  const canvas = LabelCanvas(width: 5000, height: 2500);
  group('SnapEngine', () {
    test('snaps left edge to another element right edge with guide', () {
      const moving = Frame(x: 1040, y: 333, width: 500, height: 300);
      const other = Frame(x: 0, y: 1500, width: 1000, height: 300);
      final r = SnapEngine.snapMove(moving, [other], canvas, const SnapSettings(threshold: 80));
      expect(r.dx, -40);
      expect(r.guides, contains(const Guide(GuideAxis.vertical, 1000)));
    });
    test('snaps centre to canvas centre', () {
      const moving = Frame(x: 2230, y: 1000, width: 500, height: 500); // centerX 2480
      final r = SnapEngine.snapMove(moving, const [], canvas, const SnapSettings());
      expect(r.dx, 20);
      expect(r.guides, contains(const Guide(GuideAxis.vertical, 2500)));
    });
    test('falls back to grid when nothing near', () {
      const moving = Frame(x: 1234, y: 777, width: 10, height: 10);
      final r = SnapEngine.snapMove(
        moving,
        const [],
        canvas,
        const SnapSettings(gridSize: 100, threshold: 5),
      );
      expect(r.dx, -34);
      expect(r.dy, 23);
      expect(r.guides, isEmpty);
    });
    test('disabled snapping yields zero', () {
      const moving = Frame(x: 1234, y: 777, width: 10, height: 10);
      final r = SnapEngine.snapMove(
        moving,
        const [],
        canvas,
        const SnapSettings(gridEnabled: false, guidesEnabled: false),
      );
      expect((r.dx, r.dy), (0, 0));
    });
    test('snapValue for resize edge', () {
      final (v, g) = SnapEngine.snapValue(
        4960,
        GuideAxis.vertical,
        const [],
        canvas,
        const SnapSettings(),
      );
      expect(v, 5000);
      expect(g, const Guide(GuideAxis.vertical, 5000));
    });
  });
  group('resizeFrame', () {
    const start = Frame(x: 100, y: 100, width: 1000, height: 500);
    test('right/bottom handles grow', () {
      expect(
        resizeFrame(start, ResizeHandle.bottomRight, 200, 100),
        const Frame(x: 100, y: 100, width: 1200, height: 600),
      );
    });
    test('left/top handles move origin, opposite edge fixed', () {
      final r = resizeFrame(start, ResizeHandle.topLeft, 100, 50);
      expect(r, const Frame(x: 200, y: 150, width: 900, height: 450));
    });
    test('cannot flip or go below min size', () {
      final r = resizeFrame(start, ResizeHandle.left, 5000, 0, minSize: 10);
      expect(r.width, 10);
      expect(r.right, start.right);
    });
    test('keepAspect on corners', () {
      final r = resizeFrame(start, ResizeHandle.bottomRight, 1000, 0, keepAspect: true);
      expect(r.width / r.height, closeTo(2, 0.01));
      expect(r.width, 2000);
      final l = resizeFrame(start, ResizeHandle.topLeft, -1000, 0, keepAspect: true);
      expect(l.right, start.right);
      expect(l.bottom, start.bottom);
    });
    test('keeps rotation', () {
      expect(resizeFrame(start.copyWith(rotation: 30), ResizeHandle.right, 10, 0).rotation, 30);
    });
  });
}
