import 'package:meta/meta.dart';

import 'question_graph.dart';

/// Immutable state of one wizard run: the answers, the path walked so far
/// (for «رجوع») and the current question. Pure; the UI only renders it.
@immutable
class WizardSession {
  WizardSession._(this.graph, this.answers, this.history, this.current, this.previous);

  /// [previous] are the answers of the last finished run; questions marked
  /// `remember` take their default from it.
  factory WizardSession.start(QuestionGraph graph, {Map<String, Object?> previous = const {}}) =>
      WizardSession._(graph, const {}, const [], graph.start, previous);

  final QuestionGraph graph;
  final Map<String, Object?> answers;

  /// Question ids answered or skipped, in order.
  final List<String> history;

  /// `null` once the wizard is finished.
  final String? current;
  final Map<String, Object?> previous;

  bool get isDone => current == null;

  /// Answers of the questions on the walked path only (answers left behind
  /// by going back and taking another branch are dropped).
  Map<String, Object?> get effectiveAnswers => {
    for (final id in history)
      if (answers.containsKey(id)) id: answers[id],
  };
  bool get canGoBack => history.isNotEmpty;
  Question? get question => current == null ? null : graph[current!];

  /// The smart default for [q]: purpose-specific defaults first, then the
  /// previous run's answer for `remember` questions, then a catch-all
  /// default (an empty `when`).
  Object? defaultFor(Question q) {
    for (final d in q.defaults) {
      if (d.condition.when.isNotEmpty && d.condition.matches(answers)) return d.value;
    }
    if (q.remember && previous.containsKey(q.id)) return previous[q.id];
    for (final d in q.defaults) {
      if (d.condition.when.isEmpty) return d.value;
    }
    return null;
  }

  WizardSession answer(Object? value) {
    final q = question;
    if (q == null) throw StateError('wizard finished');
    final a = {...answers, q.id: value};
    return WizardSession._(graph, Map.unmodifiable(a), [...history, q.id], q.nextId(a), previous);
  }

  /// Skips the question (its answer is removed). Non-skippable questions
  /// take their default instead; without one, skipping is refused.
  WizardSession skip() {
    final q = question;
    if (q == null) throw StateError('wizard finished');
    if (!q.skippable) {
      final d = defaultFor(q);
      if (d == null) throw StateError('${q.id} is required');
      return answer(d);
    }
    final a = {...answers}..remove(q.id);
    return WizardSession._(graph, Map.unmodifiable(a), [...history, q.id], q.nextId(a), previous);
  }

  /// Pre-answers questions (e.g. from a library product) without moving:
  /// each one shows the value when reached. Unknown ids are ignored.
  WizardSession prefill(Map<String, Object?> values) {
    final a = {...answers};
    for (final e in values.entries) {
      if (graph.questions.containsKey(e.key) && e.value != null) a[e.key] = e.value;
    }
    return WizardSession._(graph, Map.unmodifiable(a), history, current, previous);
  }

  /// Returns to the previous question, keeping its answer as the prefill.
  WizardSession back() {
    if (history.isEmpty) return this;
    final prev = history.last;
    return WizardSession._(graph, answers, history.sublist(0, history.length - 1), prev, previous);
  }

  /// Questions still ahead if every one is answered with its default.
  List<String> pathAhead() {
    final out = <String>[];
    var a = {...answers};
    var id = current;
    while (id != null && out.length < graph.questions.length) {
      out.add(id);
      final q = graph[id];
      final d = a[id] ?? defaultFor(q);
      if (d != null) a = {...a, id: d};
      id = q.nextId(a);
    }
    return out;
  }

  /// 0..1 for the progress bar.
  double get progress {
    if (isDone) return 1;
    final ahead = pathAhead().length;
    return history.length / (history.length + ahead);
  }
}
