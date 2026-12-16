import 'package:meta/meta.dart';

import '../intent/assistant_plan.dart';

/// Pluggable "brain" of the assistant. The shipped provider is local and
/// rule-based. A cloud/LLM provider can implement this interface later; none
/// is bundled, no API key is read, and [AssistantSettings] keeps cloud use
/// off unless the user enables it AND gives consent (stored in `consents`).
abstract interface class AssistantProvider {
  String get id;

  /// True when the request never leaves the device.
  bool get isLocal;
  Future<AssistantPlan> interpret(
    String request, {
    bool hasOpenDesign = false,
    bool hasData = false,
  });
}

class RuleBasedProvider implements AssistantProvider {
  const RuleBasedProvider();
  @override
  String get id => 'local.rules';
  @override
  bool get isLocal => true;
  @override
  Future<AssistantPlan> interpret(
    String request, {
    bool hasOpenDesign = false,
    bool hasData = false,
  }) async => AssistantPlanner.plan(request, hasOpenDesign: hasOpenDesign, hasData: hasData);
}

class AssistantUnavailable implements Exception {
  AssistantUnavailable(this.code);
  final String code;
  @override
  String toString() => 'AssistantUnavailable($code)';
}

/// Placeholder for a future cloud model: always refuses. Exists so the UI and
/// tests exercise the "cloud off" path.
class DisabledCloudProvider implements AssistantProvider {
  const DisabledCloudProvider();
  @override
  String get id => 'cloud.disabled';
  @override
  bool get isLocal => false;
  @override
  Future<AssistantPlan> interpret(
    String request, {
    bool hasOpenDesign = false,
    bool hasData = false,
  }) => Future.error(AssistantUnavailable('cloud.disabled'));
}

@immutable
class AssistantSettings {
  const AssistantSettings({this.cloudEnabled = false, this.cloudConsent = false});
  final bool cloudEnabled;
  final bool cloudConsent;
}

/// Picks the provider: the local one unless cloud is enabled, consented and
/// a cloud provider is registered.
class ProviderRegistry {
  ProviderRegistry({this.local = const RuleBasedProvider(), this.cloud});
  final AssistantProvider local;
  final AssistantProvider? cloud;

  AssistantProvider select(AssistantSettings s) =>
      (s.cloudEnabled && s.cloudConsent && cloud != null) ? cloud! : local;
}
