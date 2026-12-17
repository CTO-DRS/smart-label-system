import 'package:meta/meta.dart';

import '../wizard/question_graph.dart' show LocalText;
import 'guidance_memory.dart';
import 'guidance_rules.dart';

/// A rule that fired, with `{fact}` placeholders filled in.
@immutable
class GuidanceTip {
  const GuidanceTip(this.rule, this.title, this.body);
  final GuidanceRule rule;
  final LocalText title, body;
  String get id => rule.id;
}

/// Evaluates the JSON rules against facts and the user's memory. Pure and
/// offline; the app gathers the facts and renders the tips.
@immutable
class GuidanceEngine {
  GuidanceEngine(List<GuidanceRule> rules, {this.coach = const [], this.tour = const []})
    : rules = List.unmodifiable(rules) {
    final ids = <String>{};
    for (final r in rules) {
      if (!ids.add(r.id)) throw FormatException('duplicate rule', r.id);
    }
  }

  factory GuidanceEngine.fromJson(Map<String, Object?> j) => GuidanceEngine(
    [for (final r in (j['rules']! as List).cast<Map<String, Object?>>()) GuidanceRule.fromJson(r)],
    coach: [
      for (final c in (j['coach'] as List? ?? const []).cast<Map<String, Object?>>())
        CoachStep.fromJson(c),
    ],
    tour: [for (final t in (j['tour'] as List? ?? const [])) LocalText.fromJson(t)],
  );

  final List<GuidanceRule> rules;
  final List<CoachStep> coach;

  /// The first-run tour: short inline pages, never a blocking overlay.
  final List<LocalText> tour;

  /// Tips for [screen] (or all screens when null), highest priority first.
  List<GuidanceTip> evaluate(Map<String, Object?> facts, GuidanceMemory memory, {String? screen}) {
    final out = <GuidanceTip>[];
    for (final r in rules) {
      if (screen != null && r.screens.isNotEmpty && !r.screens.contains(screen)) continue;
      if (r.dismissible && memory.isDismissed(r.id)) continue;
      if (!r.isWarning && memory.expert && r.beginnerOnly) continue;
      final mk = r.masteryKey;
      if (mk != null && !r.isWarning && memory.masteryOf(mk) >= r.masteryCount) continue;
      if (!r.when.every((c) => c.test(facts))) continue;
      out.add(GuidanceTip(r, _fill(r.title, facts), _fill(r.body, facts)));
    }
    out.sort((a, b) => b.rule.priority.compareTo(a.rule.priority));
    return out;
  }

  /// The single «الخطوة التالية» card for Home.
  GuidanceTip? next(Map<String, Object?> facts, GuidanceMemory memory) =>
      evaluate(facts, memory, screen: 'home').firstOrNull;

  /// Coach marks of [screen] the user has not dismissed; none in expert mode.
  List<CoachStep> coachFor(String screen, GuidanceMemory memory) => memory.expert
      ? const []
      : [
          for (final c in coach)
            if (c.screen == screen && !memory.isDismissed('coach:${c.id}')) c,
        ];

  static final _ph = RegExp(r'\{([\w.]+)\}');

  static LocalText _fill(LocalText t, Map<String, Object?> f) {
    String r(String s) => s.replaceAllMapped(_ph, (m) => '${f[m[1]] ?? ''}');
    return LocalText(r(t.ar), r(t.en));
  }
}
