import 'package:meta/meta.dart';

import '../wizard/question_graph.dart' show LocalText;

/// One test on a fact: `{"fact": "printers", "op": "eq", "value": 0}`.
/// Ops: eq, ne, gt, gte, lt, lte, in, truthy, falsy. A missing fact never
/// matches except for `falsy`.
@immutable
class FactCondition {
  const FactCondition(this.fact, this.op, [this.value]);
  factory FactCondition.fromJson(Map<String, Object?> j) =>
      FactCondition(j['fact']! as String, (j['op'] as String?) ?? 'eq', j['value']);

  final String fact, op;
  final Object? value;

  static const ops = {'eq', 'ne', 'gt', 'gte', 'lt', 'lte', 'in', 'truthy', 'falsy'};

  bool test(Map<String, Object?> facts) {
    final v = facts[fact];
    bool truthy(Object? x) => switch (x) {
      null || false || 0 || '' => false,
      final List l => l.isNotEmpty,
      _ => true,
    };
    if (op == 'falsy') return !truthy(v);
    if (v == null) return false;
    num? n(Object? x) => x is num ? x : num.tryParse('$x');
    return switch (op) {
      'truthy' => truthy(v),
      'eq' => '$v' == '$value',
      'ne' => '$v' != '$value',
      'in' => (value as List? ?? const []).map((e) => '$e').contains('$v'),
      'gt' => (n(v) ?? 0) > (n(value) ?? 0),
      'gte' => (n(v) ?? 0) >= (n(value) ?? 0),
      'lt' => (n(v) ?? 0) < (n(value) ?? 0),
      'lte' => (n(v) ?? 0) <= (n(value) ?? 0),
      _ => throw FormatException('unknown op', op),
    };
  }
}

/// The button a tip offers. [kind] is an app action id (`route`, `fix`,
/// `wizard`, …); [arg] its argument (a route path, a fact name, …).
@immutable
class GuidanceAction {
  const GuidanceAction(this.kind, this.label, {this.arg});
  factory GuidanceAction.fromJson(Map<String, Object?> j) => GuidanceAction(
    j['kind']! as String,
    LocalText.fromJson(j['label']),
    arg: j['arg'] as String?,
  );
  final String kind;
  final LocalText label;
  final String? arg;
}

/// One guidance rule from `assets/smart/guidance_rules.json`.
@immutable
class GuidanceRule {
  const GuidanceRule({
    required this.id,
    required this.title,
    required this.body,
    this.priority = 50,
    this.when = const [],
    this.screens = const {},
    this.action,
    this.level = 'tip',
    this.beginnerOnly = false,
    this.masteryKey,
    this.masteryCount = 3,
    this.dismissible = true,
  });

  factory GuidanceRule.fromJson(Map<String, Object?> j) {
    final m = (j['untilMastered'] as Map?)?.cast<String, Object?>();
    final when = [
      for (final c in (j['when'] as List? ?? const []).cast<Map<String, Object?>>())
        FactCondition.fromJson(c),
    ];
    for (final c in when) {
      if (!FactCondition.ops.contains(c.op)) throw FormatException('${j['id']}: op', c.op);
    }
    return GuidanceRule(
      id: j['id']! as String,
      title: LocalText.fromJson(j['title']),
      body: LocalText.fromJson(j['body']),
      priority: (j['priority'] as num?)?.toInt() ?? 50,
      when: when,
      screens: {for (final s in (j['screens'] as List? ?? const [])) '$s'},
      action: j['action'] == null
          ? null
          : GuidanceAction.fromJson((j['action']! as Map).cast<String, Object?>()),
      level: (j['level'] as String?) ?? 'tip',
      beginnerOnly: (j['beginnerOnly'] as bool?) ?? false,
      masteryKey: m?['key'] as String?,
      masteryCount: (m?['count'] as num?)?.toInt() ?? 3,
      dismissible: (j['dismissible'] as bool?) ?? true,
    );
  }

  final String id;
  final LocalText title, body;

  /// Higher first. Warnings are usually ≥ 80.
  final int priority;

  /// All must hold.
  final List<FactCondition> when;

  /// Where the tip may show; empty = everywhere.
  final Set<String> screens;
  final GuidanceAction? action;

  /// `tip`, `next` (a next-step suggestion) or `warning`.
  final String level;

  /// Hidden in expert mode (warnings never are).
  final bool beginnerOnly;
  final String? masteryKey;
  final int masteryCount;
  final bool dismissible;

  bool get isWarning => level == 'warning';
}

/// A coach mark: a bubble pointing at the widget whose `Key` is
/// [target], with «أرني» (highlight) and, when [doAction] is set,
/// «نفّذها عني» (the app runs that action).
@immutable
class CoachStep {
  const CoachStep(this.id, this.screen, this.target, this.title, this.body, {this.doAction});
  factory CoachStep.fromJson(Map<String, Object?> j) => CoachStep(
    j['id']! as String,
    j['screen']! as String,
    j['target']! as String,
    LocalText.fromJson(j['title']),
    LocalText.fromJson(j['body']),
    doAction: j['do'] as String?,
  );
  final String id, screen, target;
  final LocalText title, body;
  final String? doAction;
}
