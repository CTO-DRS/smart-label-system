import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:sls_assistant/sls_assistant.dart';
import 'package:sls_core/sls_core.dart';
import 'package:uuid/uuid.dart';

import '../../designs/design_service.dart';

/// What the assistant screen shows: the request, the plan it understood and
/// a preview of the label it would generate. Nothing is persisted until the
/// user runs the plan.
@immutable
class AssistantState {
  const AssistantState({this.request = '', this.plan, this.preview, this.busy = false, this.error});
  final String request;
  final AssistantPlan? plan;
  final LabelDocument? preview;
  final bool busy;
  final Object? error;

  bool get createsDesign => plan?.steps.any((s) => s.kind == PlanStepKind.createDesign) ?? false;
}

/// Local, rule-based assistant (no network). Cloud stays off: the registry
/// only selects a cloud provider when enabled *and* consented.
final assistantProviderRegistry = Provider<ProviderRegistry>((ref) => ProviderRegistry());

class AssistantController extends Notifier<AssistantState> {
  static const _uuid = Uuid();

  /// Fixed clock for previews so generated samples are stable; the real
  /// design is generated again with the real time on [createDesign].
  DateTime Function() clock = DateTime.now;

  @override
  AssistantState build() => const AssistantState();

  Future<void> interpret(String request) async {
    final text = request.trim();
    if (text.isEmpty) return;
    state = AssistantState(request: text, busy: true);
    try {
      final provider = ref.read(assistantProviderRegistry).select(const AssistantSettings());
      final plan = await provider.interpret(text);
      final preview = plan.steps.any((s) => s.kind == PlanStepKind.createDesign)
          ? DesignGenerator.generate(plan.intent, id: 'preview', now: clock())
          : null;
      state = AssistantState(request: text, plan: plan, preview: preview);
    } catch (e) {
      state = AssistantState(request: text, error: e);
    }
  }

  /// Generates and stores the design; returns its id for the editor.
  Future<String?> createDesign() async {
    final plan = state.plan;
    if (plan == null || !state.createsDesign) return null;
    state = AssistantState(request: state.request, plan: plan, preview: state.preview, busy: true);
    final doc = DesignGenerator.generate(plan.intent, id: _uuid.v4(), now: clock());
    final id = await ref.read(designServiceProvider).createDocument(doc);
    state = AssistantState(request: state.request, plan: plan, preview: state.preview);
    return id;
  }

  void reset() => state = const AssistantState();
}

final assistantControllerProvider =
    NotifierProvider.autoDispose<AssistantController, AssistantState>(AssistantController.new);
