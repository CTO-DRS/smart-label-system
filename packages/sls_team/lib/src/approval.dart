import 'package:meta/meta.dart';

import 'roles.dart';

/// Optional print approval (ADR 0018): an operator's job needs a supervisor
/// or admin when it prints more than [maxLabels] labels or uses one of
/// [templateIds]. Off by default. Supervisors and admins never wait.
@immutable
class ApprovalPolicy {
  const ApprovalPolicy({this.enabled = false, this.maxLabels, this.templateIds = const {}});

  static const off = ApprovalPolicy();

  final bool enabled;

  /// Jobs of more labels than this need approval; `null` = no limit.
  final int? maxLabels;

  /// Designs whose every print needs approval.
  final Set<String> templateIds;

  /// Why a job needs approval, or `null` when it may print now.
  ApprovalReason? check({required Role? role, required int labels, String? templateId}) {
    if (!enabled || role == null || role != Role.operator) return null;
    if (templateId != null && templateIds.contains(templateId)) return ApprovalReason.template;
    final m = maxLabels;
    if (m != null && labels > m) return ApprovalReason.tooMany;
    return null;
  }

  /// Who may approve.
  static bool canApprove(Role? role) => Permissions.can(role, Permission.approve) && role != null;

  ApprovalPolicy copyWith({bool? enabled, int? Function()? maxLabels, Set<String>? templateIds}) =>
      ApprovalPolicy(
        enabled: enabled ?? this.enabled,
        maxLabels: maxLabels == null ? this.maxLabels : maxLabels(),
        templateIds: templateIds ?? this.templateIds,
      );

  Map<String, Object?> toJson() => {
    'enabled': enabled,
    'maxLabels': maxLabels,
    'templates': [...templateIds]..sort(),
  };

  static ApprovalPolicy fromJson(Object? j) {
    if (j is! Map) return off;
    final m = j['maxLabels'];
    return ApprovalPolicy(
      enabled: j['enabled'] == true,
      maxLabels: m is num && m >= 0 ? m.toInt() : null,
      templateIds: {
        for (final t in (j['templates'] as List? ?? const []))
          if (t is String) t,
      },
    );
  }

  @override
  bool operator ==(Object other) =>
      other is ApprovalPolicy &&
      other.enabled == enabled &&
      other.maxLabels == maxLabels &&
      other.templateIds.length == templateIds.length &&
      other.templateIds.containsAll(templateIds);
  @override
  int get hashCode => Object.hash(enabled, maxLabels, Object.hashAllUnordered(templateIds));
}

enum ApprovalReason { tooMany, template }
