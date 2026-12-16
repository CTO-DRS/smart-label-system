import 'package:sls_core/sls_core.dart';
import 'package:sls_layout/sls_layout.dart';
import 'package:test/test.dart';

import 'helpers.dart';

void main() {
  group('add/remove', () {
    test('add puts element on top and selects it', () {
      final e = engineWith([rect('a', 0, 0, z: 5)]);
      expect(e.execute(AddElement(rect('b', 10, 10))), isTrue);
      expect(e.document.elementById('b')!.zIndex, 6);
      expect(e.selection, {'b'});
      expect(() => e.execute(AddElement(rect('b', 0, 0))), throwsArgumentError);
    });
    test('remove skips locked and prunes empty groups', () {
      final e = engineWith(
        [rect('a', 0, 0, group: 'g'), rect('b', 0, 0, group: 'g'), rect('c', 0, 0, locked: true)],
        groups: const [ElementGroup(id: 'g')],
      );
      e.select(['a']);
      expect(e.selection, {'a', 'b'}, reason: 'group expansion');
      e.execute(const RemoveElements({'a', 'b', 'c'}));
      expect(e.document.elements.map((x) => x.id), ['c']);
      expect(e.document.groups, isEmpty);
      expect(e.selection, isEmpty);
    });
  });
  group('move/frames/rotate', () {
    test('move translates unlocked only; zero move is no-op', () {
      final e = engineWith([rect('a', 0, 0), rect('b', 0, 0, locked: true)]);
      expect(e.execute(const MoveElements({'a', 'b'}, 150, -50)), isTrue);
      expect(f(e, 'a'), const Frame(x: 150, y: -50, width: 1000, height: 500));
      expect(f(e, 'b').x, 0);
      expect(e.execute(const MoveElements({'a'}, 0, 0)), isFalse);
      expect(e.execute(const MoveElements({'b'}, 10, 0)), isFalse);
    });
    test('SetFrames rejects negative sizes', () {
      final e = engineWith([rect('a', 0, 0)]);
      expect(
        () => e.execute(const SetFrames({'a': Frame(x: 0, y: 0, width: -1, height: 1)})),
        throwsArgumentError,
      );
    });
    test('rotate normalizes', () {
      final e = engineWith([rect('a', 0, 0)]);
      e.execute(const RotateElements({'a'}, -90));
      expect(f(e, 'a').rotation, 270);
    });
  });
  group('update/lock', () {
    test('update replaces; locked refuses unless unlocking', () {
      final t = const TextElement(
        ElementCommon(id: 't', frame: Frame(x: 0, y: 0, width: 10, height: 10)),
        text: 'a',
      );
      final e = engineWith([t]);
      e.execute(UpdateElements([t.copyWith(text: 'b')]));
      expect((e.document.elementById('t')! as TextElement).text, 'b');
      e.execute(const SetLocked({'t'}, locked: true));
      final locked = e.document.elementById('t')! as TextElement;
      expect(e.execute(UpdateElements([locked.copyWith(text: 'c')])), isFalse);
      expect(e.execute(UpdateElements([locked.withCommon(locked: false)])), isTrue);
      expect(() => e.execute(UpdateElements([rect('t', 0, 0)])), throwsArgumentError);
    });
  });
  group('align/distribute', () {
    test('align left/right/center to selection bounds', () {
      final e = engineWith([rect('a', 100, 0, w: 1000), rect('b', 500, 800, w: 2000)]);
      e.execute(const AlignElements({'a', 'b'}, AlignMode.right));
      expect(f(e, 'a').right, 2500);
      expect(f(e, 'b').right, 2500);
      e.execute(const AlignElements({'a', 'b'}, AlignMode.top));
      expect(f(e, 'b').y, 0);
      e.execute(const AlignElements({'a', 'b'}, AlignMode.centerH));
      expect(f(e, 'a').centerX, f(e, 'b').centerX);
    });
    test('single element aligns to canvas', () {
      final e = engineWith([rect('a', 100, 100, w: 1000, h: 500)]);
      e.execute(const AlignElements({'a'}, AlignMode.centerH));
      expect(f(e, 'a').x, 4500);
      e.execute(const AlignElements({'a'}, AlignMode.bottom));
      expect(f(e, 'a').bottom, 5000);
    });
    test('distribute equal gaps, outer fixed', () {
      final e = engineWith([
        rect('a', 0, 0, w: 100),
        rect('b', 150, 0, w: 100),
        rect('c', 1000, 0, w: 100),
      ]);
      e.execute(const DistributeElements({'a', 'b', 'c'}, DistributeAxis.horizontal));
      expect(f(e, 'a').x, 0);
      expect(f(e, 'b').x, 500);
      expect(f(e, 'c').x, 1000);
      expect(e.execute(const DistributeElements({'a', 'b'}, DistributeAxis.horizontal)), isFalse);
    });
  });
  group('z-order', () {
    List<String> order(EditorEngine e) => e.document.paintOrder.map((x) => x.id).toList();
    test('front/back/forward/backward', () {
      final e = engineWith([rect('a', 0, 0, z: 0), rect('b', 0, 0, z: 1), rect('c', 0, 0, z: 2)]);
      e.execute(const ReorderElements({'a'}, ZOrderOp.bringToFront));
      expect(order(e), ['b', 'c', 'a']);
      e.execute(const ReorderElements({'a'}, ZOrderOp.sendToBack));
      expect(order(e), ['a', 'b', 'c']);
      e.execute(const ReorderElements({'a'}, ZOrderOp.bringForward));
      expect(order(e), ['b', 'a', 'c']);
      e.execute(const ReorderElements({'c'}, ZOrderOp.sendBackward));
      expect(order(e), ['b', 'c', 'a']);
      expect(e.execute(const ReorderElements({'a'}, ZOrderOp.bringToFront)), isFalse);
    });
    test('move one element to a paint-order index (layers drag), clamped, undoable', () {
      final e = engineWith([
        rect('a', 0, 0, z: 0),
        rect('b', 0, 0, z: 1),
        rect('c', 0, 0, z: 2),
        rect('d', 0, 0, z: 3),
      ]);
      expect(e.execute(const MoveInPaintOrder('d', 1)), isTrue);
      expect(order(e), ['a', 'd', 'b', 'c']);
      e.execute(const MoveInPaintOrder('a', 99));
      expect(order(e), ['d', 'b', 'c', 'a']);
      e.execute(const MoveInPaintOrder('c', -5));
      expect(order(e), ['c', 'd', 'b', 'a']);
      expect(e.execute(const MoveInPaintOrder('c', 0)), isFalse, reason: 'already there');
      expect(e.execute(const MoveInPaintOrder('nope', 0)), isFalse);
      e.undo();
      expect(order(e), ['d', 'b', 'c', 'a']);
    });
  });
  group('group/ungroup', () {
    test('group needs 2+, ungroup dissolves', () {
      final e = engineWith([rect('a', 0, 0), rect('b', 0, 0), rect('c', 0, 0)]);
      e.select(['a']);
      expect(e.groupSelection(), isFalse);
      e.select(['a', 'b']);
      expect(e.groupSelection(), isTrue);
      final gid = e.document.elementById('a')!.groupId;
      expect(gid, isNotNull);
      expect(e.document.groups.single.id, gid);
      e.select(['a']);
      expect(e.ungroupSelection(), isTrue);
      expect(e.document.groups, isEmpty);
      expect(e.document.elementById('b')!.groupId, isNull);
    });
    test('regrouping moves members out of the old group and prunes it', () {
      final e = engineWith(
        [rect('a', 0, 0, group: 'g'), rect('b', 0, 0, group: 'g'), rect('c', 0, 0)],
        groups: const [ElementGroup(id: 'g')],
      );
      e.execute(const GroupElements({'a', 'b', 'c'}, groupId: 'h'));
      expect(e.document.groups.map((g) => g.id), ['h']);
    });
  });
  group('duplicate/copy/paste', () {
    test('duplicate offsets, new ids, preserves grouping, unlocks', () {
      final e = engineWith(
        [rect('a', 0, 0, group: 'g'), rect('b', 100, 0, group: 'g', locked: true)],
        groups: const [ElementGroup(id: 'g', name: 'G')],
      );
      e.select(['a']);
      expect(e.duplicateSelection(), isTrue);
      expect(e.document.elements, hasLength(4));
      final copies = e.state.selectedElements;
      expect(copies, hasLength(2));
      expect(copies.map((c) => c.groupId).toSet(), hasLength(1));
      expect(copies.first.groupId, isNot('g'));
      expect(copies.every((c) => !c.locked), isTrue);
      expect(copies.first.frame.x, 100);
      expect(e.document.groups.last.name, 'G');
    });
    test('copy/paste through clipboard text; garbage rejected', () {
      final e = engineWith([rect('a', 0, 0)]);
      e.select(['a']);
      final clip = e.copySelection()!;
      expect(e.paste(clip), isTrue);
      expect(e.document.elements, hasLength(2));
      expect(e.paste('{"format":"other"}'), isFalse);
      expect(e.paste('not json'), isFalse);
      e.clearSelection();
      expect(e.copySelection(), isNull);
    });
  });
  test('resize canvas & rename validate', () {
    final e = engineWith([]);
    expect(e.execute(const ResizeCanvas(5000, 2500)), isTrue);
    expect(() => e.execute(const ResizeCanvas(10, 2500)), throwsRangeError);
    expect(e.execute(const RenameDocument('  ملصق  ')), isTrue);
    expect(e.document.name, 'ملصق');
    expect(() => e.execute(const RenameDocument('  ')), throwsArgumentError);
  });
}
