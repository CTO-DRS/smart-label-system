import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:sls_printing/sls_printing.dart';
import 'package:sls_team/sls_team.dart';

import '../../../app/providers.dart';
import '../../queue/application/queue_providers.dart';
import '../application/team_controller.dart';
import 'approval_dialog.dart';

/// Approves or rejects a held queue job. A signed-in supervisor or admin
/// decides at once; anyone else is asked for an approver's PIN (same
/// device, ADR 0018).
Future<void> decideApproval(
  BuildContext context,
  WidgetRef ref,
  QueueJob job, {
  required bool approve,
}) async {
  final team = ref.read(teamProvider);
  final me = team.current;
  final by = me != null && ApprovalPolicy.canApprove(me.role)
      ? me.name
      : await askApprover(context, ref, null);
  if (by == null) return;
  final q = await ref.read(queueEngineProvider.future);
  final ok = approve ? await q.approve(job.id, by) : await q.reject(job.id, by);
  if (!ok) return;
  await ref.read(auditRepositoryProvider).append(
    approve ? 'print.approved' : 'print.rejected',
    'queue_job',
    job.id,
    {'name': job.title, 'approver': by, 'requestedBy': ?job.requestedBy},
  );
}
