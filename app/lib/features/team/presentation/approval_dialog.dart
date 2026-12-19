import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:sls_team/sls_team.dart';

import '../../../app/providers.dart';
import '../../../shared/l10n/gen/app_localizations.dart';
import '../application/team_controller.dart';
import 'pin_field.dart';

/// Why an operator's job waits, from the policy (null = print now).
ApprovalReason? approvalNeeded(WidgetRef ref, {required int labels, String? designId}) {
  final s = ref.read(teamProvider);
  return s.policy.check(role: s.role, labels: labels, templateId: designId);
}

String reasonText(AppLocalizations l, ApprovalReason r, int? max) => switch (r) {
  ApprovalReason.tooMany => l.approvalReasonTooMany('${max ?? 0}'),
  ApprovalReason.template => l.approvalReasonTemplate,
};

/// Before a direct print: true when no approval is needed, or a supervisor
/// or admin approved on this device with their PIN (same-device approval,
/// ADR 0018). The approval is written to the audit log.
Future<bool> ensureApproved(
  BuildContext context,
  WidgetRef ref, {
  required int labels,
  String? designId,
  String? title,
}) async {
  final reason = approvalNeeded(ref, labels: labels, designId: designId);
  if (reason == null) return true;
  final by = await askApprover(context, ref, reason);
  if (by == null) return false;
  await ref.read(auditRepositoryProvider).append('print.approved', 'design', designId, {
    'approver': by,
    'labels': labels,
    'title': ?title,
  });
  return true;
}

/// Asks a supervisor or admin for their PIN; returns their name.
Future<String?> askApprover(BuildContext context, WidgetRef ref, ApprovalReason? reason) =>
    showDialog<String>(
      context: context,
      builder: (_) => _ApproverDialog(reason: reason),
    );

class _ApproverDialog extends ConsumerStatefulWidget {
  const _ApproverDialog({this.reason});
  final ApprovalReason? reason;
  @override
  ConsumerState<_ApproverDialog> createState() => _ApproverDialogState();
}

class _ApproverDialogState extends ConsumerState<_ApproverDialog> {
  String? _user, _error;
  final _pin = TextEditingController();
  var _busy = false;

  @override
  void dispose() {
    _pin.dispose();
    super.dispose();
  }

  Future<void> _ok() async {
    final l = AppLocalizations.of(context);
    final id = _user;
    if (id == null) return;
    setState(() => _busy = true);
    final r = await ref.read(teamProvider.notifier).verifyApprover(id, _pin.text);
    if (!mounted) return;
    if (r.ok) return Navigator.pop(context, r.user!.name);
    setState(() {
      _busy = false;
      _pin.clear();
      _error = loginErrorText(l, r);
    });
  }

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    final team = ref.watch(teamProvider);
    final approvers = team.approvers;
    _user ??= approvers.isEmpty ? null : approvers.first.id;
    final r = widget.reason;
    return AlertDialog(
      key: const Key('approval-dialog'),
      title: Text(l.approvalTitle),
      content: SizedBox(
        width: 380,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            if (r != null) Text(reasonText(l, r, team.policy.maxLabels)),
            const SizedBox(height: 12),
            DropdownButtonFormField<String>(
              key: const Key('approval-user'),
              initialValue: _user,
              decoration: InputDecoration(labelText: l.approvalApprover),
              items: [
                for (final u in approvers)
                  DropdownMenuItem(value: u.id, child: Text('${u.name} · ${u.role.ar}')),
              ],
              onChanged: (v) => setState(() => _user = v),
            ),
            const SizedBox(height: 12),
            PinField(
              key: const Key('approval-pin'),
              controller: _pin,
              label: l.teamPin,
              onSubmitted: (_) => _ok(),
            ),
            if (_error != null) ...[
              const SizedBox(height: 8),
              Text(_error!, style: TextStyle(color: Theme.of(context).colorScheme.error)),
            ],
          ],
        ),
      ),
      actions: [
        TextButton(onPressed: () => Navigator.pop(context), child: Text(l.cancel)),
        FilledButton(
          key: const Key('approval-ok'),
          onPressed: _busy || _user == null ? null : _ok,
          child: Text(l.approvalApprove),
        ),
      ],
    );
  }
}

/// Arabic text for a failed PIN.
String loginErrorText(AppLocalizations l, LoginResult r) => switch (r.status) {
  LoginStatus.ok => '',
  LoginStatus.wrongPin => l.teamWrongPin('${r.attemptsLeft}'),
  LoginStatus.locked => l.teamLocked(
    '${(r.lockedUntil!.difference(DateTime.now()).inSeconds / 60).ceil().clamp(1, 60)}',
  ),
  LoginStatus.unknownUser => l.teamUnknownUser,
};
