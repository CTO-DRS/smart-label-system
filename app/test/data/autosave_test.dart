import 'package:flutter_test/flutter_test.dart';
import 'package:sls_app/data/autosave/autosave_controller.dart';
import 'package:sls_core/sls_core.dart';

LabelDocument doc(String name) =>
    LabelDocument(id: 'd', name: name, canvas: const LabelCanvas(width: 5000, height: 2500));

void main() {
  test('debounces: many schedules -> one save of the latest document', () async {
    final saved = <String>[];
    final a = AutosaveController((d) async {
      saved.add(d.name);
      return saved.length;
    }, debounce: const Duration(milliseconds: 30));
    for (var i = 0; i < 10; i++) {
      a.schedule(doc('v$i'));
    }
    expect(a.status.value, AutosaveStatus.pending);
    await Future<void>.delayed(const Duration(milliseconds: 80));
    expect(saved, ['v9']);
    expect(a.status.value, AutosaveStatus.saved);
    await a.dispose();
  });

  test('saves never overlap; newest pending doc is written after', () async {
    var running = 0, maxRunning = 0;
    final saved = <String>[];
    final a = AutosaveController((d) async {
      running++;
      maxRunning = running > maxRunning ? running : maxRunning;
      await Future<void>.delayed(const Duration(milliseconds: 40));
      saved.add(d.name);
      running--;
      return 1;
    }, debounce: const Duration(milliseconds: 5));
    a.schedule(doc('a'));
    await Future<void>.delayed(const Duration(milliseconds: 15));
    a.schedule(doc('b'));
    await a.flush();
    await Future<void>.delayed(const Duration(milliseconds: 100));
    expect(maxRunning, 1);
    expect(saved.last, 'b');
    await a.dispose();
  });

  test('flush writes immediately; errors surface as status', () async {
    final a = AutosaveController(
      (d) async => throw StateError('disk full'),
      debounce: const Duration(seconds: 10),
    );
    a.schedule(doc('x'));
    await a.flush();
    expect(a.status.value, AutosaveStatus.error);
    expect(a.lastError, isA<StateError>());
    await a.dispose();
  });

  test('dispose flushes pending work', () async {
    final saved = <String>[];
    final a = AutosaveController((d) async {
      saved.add(d.name);
      return 1;
    }, debounce: const Duration(seconds: 10));
    a.schedule(doc('last'));
    await a.dispose();
    expect(saved, ['last']);
  });
}
