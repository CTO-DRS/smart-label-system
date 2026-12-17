import 'package:meta/meta.dart';

/// Kinds of wizard questions. Each kind has a fixed answer shape (see
/// `WizardAnswers`): choice/text → `String`; money → `{amount, currency}`;
/// barcode → `{type, value}`; date → `{kind, calendar, value}`; number →
/// `num`; size → `{w, h}` in hmm (optionally `stock`).
enum QuestionType { choice, text, money, barcode, date, number, size }

/// A localized string from the JSON assets (`{"ar": …, "en": …}`).
@immutable
class LocalText {
  const LocalText(this.ar, this.en);
  factory LocalText.fromJson(Object? j) {
    if (j is String) return LocalText(j, j);
    final m = (j as Map?)?.cast<String, Object?>() ?? const {};
    final ar = (m['ar'] as String?) ?? (m['en'] as String?) ?? '';
    return LocalText(ar, (m['en'] as String?) ?? ar);
  }
  final String ar, en;
  String of(String lang) => lang == 'ar' ? ar : en;
}

@immutable
class QuestionOption {
  const QuestionOption(this.value, this.label, {this.icon});
  factory QuestionOption.fromJson(Map<String, Object?> j) =>
      QuestionOption(j['value']! as String, LocalText.fromJson(j), icon: j['icon'] as String?);
  final String value;
  final LocalText label;
  final String? icon;
}

/// `{"when": {"purpose": ["food", "pharmacy"]}, …}`: every listed question
/// must have one of the values. An empty `when` always matches.
@immutable
class AnswerCondition {
  const AnswerCondition(this.when);
  factory AnswerCondition.fromJson(Object? j) => AnswerCondition({
    for (final e in ((j as Map?)?.cast<String, Object?>() ?? const {}).entries)
      e.key: [for (final v in e.value! as List) '$v'],
  });
  final Map<String, List<String>> when;

  bool matches(Map<String, Object?> answers) {
    for (final e in when.entries) {
      final v = primaryValue(answers[e.key]);
      if (v == null || !e.value.contains(v)) return false;
    }
    return true;
  }
}

/// The value a branch compares: the string itself, a barcode's `type`, a
/// date's `kind`, a size's `stock`, a money's `currency`.
String? primaryValue(Object? answer) => switch (answer) {
  null => null,
  final String s => s,
  final num n => '$n',
  final Map m => (m['type'] ?? m['kind'] ?? m['stock'] ?? m['currency'])?.toString(),
  _ => '$answer',
};

@immutable
class Branch {
  const Branch(this.condition, this.goto);
  factory Branch.fromJson(Map<String, Object?> j) =>
      Branch(AnswerCondition.fromJson(j['when']), j['goto'] as String?);
  final AnswerCondition condition;

  /// Next question id; `null` (or `"end"`) finishes the wizard.
  final String? goto;
}

@immutable
class ConditionalDefault {
  const ConditionalDefault(this.condition, this.value);
  final AnswerCondition condition;
  final Object? value;
}

@immutable
class Question {
  const Question({
    required this.id,
    required this.type,
    required this.title,
    this.help,
    this.options = const [],
    this.next = const [],
    this.defaults = const [],
    this.skippable = true,
    this.remember = false,
    this.titleWhen = const [],
  });

  factory Question.fromJson(Map<String, Object?> j) => Question(
    id: j['id']! as String,
    type: QuestionType.values.byName(j['type']! as String),
    title: LocalText.fromJson(j['title']),
    help: j['help'] == null ? null : LocalText.fromJson(j['help']),
    options: [
      for (final o in (j['options'] as List? ?? const []).cast<Map<String, Object?>>())
        QuestionOption.fromJson(o),
    ],
    next: [
      for (final b in (j['next'] as List? ?? const []).cast<Map<String, Object?>>())
        Branch.fromJson(b),
    ],
    defaults: [
      for (final d in (j['defaults'] as List? ?? const []).cast<Map<String, Object?>>())
        ConditionalDefault(AnswerCondition.fromJson(d['when']), d['value']),
    ],
    skippable: (j['skippable'] as bool?) ?? true,
    remember: (j['remember'] as bool?) ?? false,
    titleWhen: [
      for (final t in (j['titleWhen'] as List? ?? const []).cast<Map<String, Object?>>())
        (AnswerCondition.fromJson(t['when']), LocalText.fromJson(t['title'])),
    ],
  );

  final String id;
  final QuestionType type;
  final LocalText title;
  final LocalText? help;
  final List<QuestionOption> options;
  final List<Branch> next;
  final List<ConditionalDefault> defaults;
  final bool skippable;

  /// Offer the answer from the previous wizard run as the default.
  final bool remember;

  /// Purpose-specific titles ("Recipient" instead of "Product name").
  final List<(AnswerCondition, LocalText)> titleWhen;

  LocalText titleFor(Map<String, Object?> answers) {
    for (final (c, t) in titleWhen) {
      if (c.matches(answers)) return t;
    }
    return title;
  }

  /// First matching branch; no branch means the wizard ends here.
  String? nextId(Map<String, Object?> answers) {
    for (final b in next) {
      if (b.condition.matches(answers)) return b.goto == 'end' ? null : b.goto;
    }
    return null;
  }
}

/// The branching question graph (`assets/smart/questions.json`).
@immutable
class QuestionGraph {
  QuestionGraph(this.start, List<Question> questions)
    : questions = {for (final q in questions) q.id: q} {
    if (!this.questions.containsKey(start)) throw FormatException('unknown start', start);
    for (final q in questions) {
      for (final b in q.next) {
        final g = b.goto;
        if (g != null && g != 'end' && !this.questions.containsKey(g)) {
          throw FormatException('${q.id}: unknown goto', g);
        }
      }
    }
  }

  factory QuestionGraph.fromJson(Map<String, Object?> j) => QuestionGraph(j['start']! as String, [
    for (final q in (j['questions']! as List).cast<Map<String, Object?>>()) Question.fromJson(q),
  ]);

  final String start;
  final Map<String, Question> questions;

  Question operator [](String id) => questions[id] ?? (throw ArgumentError.value(id, 'question'));
}
