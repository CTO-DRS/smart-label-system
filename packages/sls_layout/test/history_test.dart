import 'package:sls_layout/sls_layout.dart';
import 'package:test/test.dart';

import 'helpers.dart';

void main() {
  test('undo/redo restores exact states', () {
    final e = engineWith([rect('a', 0, 0)]);
    final s0 = e.document;
    e.execute(const MoveElements({'a'}, 100, 0));
    final s1 = e.document;
    e.execute(const MoveElements({'a'}, 100, 0));
    expect(e.undo(), isTrue);
    expect(e.document, s1);
    expect(e.undo(), isTrue);
    expect(e.document, s0);
    expect(e.undo(), isFalse);
    expect(e.redo(), isTrue);
    expect(e.document, s1);
    expect(e.history.nextRedoLabel, 'move');
  });
  test('new command clears redo', () {
    final e = engineWith([rect('a', 0, 0)]);
    e.execute(const MoveElements({'a'}, 100, 0));
    e.undo();
    expect(e.history.canRedo, isTrue);
    e.execute(const MoveElements({'a'}, 5, 0));
    expect(e.history.canRedo, isFalse);
  });
  test('stack is bounded', () {
    final e = engineWith([rect('a', 0, 0)], limit: 3);
    for (var i = 0; i < 10; i++) {
      e.execute(const MoveElements({'a'}, 10, 0));
    }
    expect(e.history.undoDepth, 3);
    while (e.undo()) {}
    expect(f(e, 'a').x, 70);
  });
  test('merge key collapses a drag into one step until sealed', () {
    final e = engineWith([rect('a', 0, 0)]);
    for (var i = 0; i < 5; i++) {
      e.execute(const MoveElements({'a'}, 10, 0, mergeKey: 'drag'));
    }
    e.endGesture();
    e.execute(const MoveElements({'a'}, 10, 0, mergeKey: 'drag'));
    expect(e.history.undoDepth, 2);
    e.undo();
    expect(f(e, 'a').x, 50);
    e.undo();
    expect(f(e, 'a').x, 0);
  });
  test('no-op commands are not recorded', () {
    final e = engineWith([rect('a', 0, 0)]);
    e.execute(const MoveElements({'missing'}, 10, 0));
    expect(e.history.canUndo, isFalse);
  });
  test('selection changes are not history; undo restores selection snapshot', () {
    final e = engineWith([rect('a', 0, 0), rect('b', 0, 0)]);
    e.select(['a']);
    e.execute(const RemoveElements({'a'}));
    expect(e.selection, isEmpty);
    e.undo();
    expect(e.selection, {'a'});
    e.selectAll();
    expect(e.selection, {'a', 'b'});
    e.toggle('a');
    expect(e.selection, {'b'});
    e.reset(e.document);
    expect(e.history.canUndo, isFalse);
  });
}
