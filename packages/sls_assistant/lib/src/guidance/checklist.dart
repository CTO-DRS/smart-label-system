import 'package:meta/meta.dart';

import '../wizard/question_graph.dart' show LocalText;
import 'guidance_facts.dart';

@immutable
class ChecklistStep {
  const ChecklistStep(this.id, this.title, this.route, {required this.done});
  final String id;
  final LocalText title;

  /// Where the step's button goes (`latest` opens the newest design).
  final String route;
  final bool done;
}

/// «أول ملصق في 3 خطوات»: add a printer, create a design, print it.
@immutable
class FirstLabelChecklist {
  const FirstLabelChecklist(this.steps);

  factory FirstLabelChecklist.fromFacts(Map<String, Object?> f) {
    int n(String k) => (f[k] as num?)?.toInt() ?? 0;
    return FirstLabelChecklist([
      ChecklistStep(
        'printer',
        const LocalText('أضف طابعتك وجرّبها', 'Add and test your printer'),
        '/printers',
        done: n(Facts.printers) > 0,
      ),
      ChecklistStep(
        'design',
        const LocalText('أنشئ تصميمك الأول', 'Create your first design'),
        '/create',
        done: n(Facts.designs) > 0,
      ),
      ChecklistStep(
        'print',
        const LocalText('اطبع أول ملصق', 'Print your first label'),
        'latest',
        done: n(Facts.printed) > 0,
      ),
    ]);
  }

  final List<ChecklistStep> steps;

  int get doneCount => steps.where((s) => s.done).length;
  bool get complete => doneCount == steps.length;
  double get progress => doneCount / steps.length;

  /// The first step still open.
  ChecklistStep? get current => steps.where((s) => !s.done).firstOrNull;
}
