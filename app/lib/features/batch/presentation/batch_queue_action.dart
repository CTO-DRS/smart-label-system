import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../shared/l10n/gen/app_localizations.dart';
import '../../printing/presentation/print_feedback.dart';
import '../../queue/application/queue_providers.dart';
import '../application/batch_controller.dart';

/// Sends the rows to the printer's queue (any size: the queue renders one
/// chunk at a time, so batches over the direct limit go here).
Future<void> sendBatchToQueue(BuildContext context, WidgetRef ref, BatchState s) async {
  final l = AppLocalizations.of(context);
  final t = s.template, p = s.printer;
  if (t == null || p == null) return;
  final rows = s.rows.isEmpty
      ? 1
      : (s.to ?? s.rows.length).clamp(1, s.rows.length) - (s.from ?? 1).clamp(1, s.rows.length) + 1;
  final ok = await showDialog<bool>(
    context: context,
    builder: (ctx) => AlertDialog(
      title: Text(l.queueTitle),
      content: Text(l.queueConfirm('$rows', p.info.displayName)),
      actions: [
        TextButton(onPressed: () => Navigator.pop(ctx, false), child: Text(l.cancel)),
        FilledButton(
          key: const Key('queue-confirm'),
          onPressed: () => Navigator.pop(ctx, true),
          child: Text(l.queueSend),
        ),
      ],
    ),
  );
  if (ok != true || !context.mounted) return;
  await enqueueBatch(
    ref,
    template: t,
    setup: p,
    rowCount: s.rows.length,
    sourceId: s.rows.isEmpty ? null : s.sourceId,
    from: s.from,
    to: s.to,
    copies: s.copies,
    copiesField: s.rows.isEmpty ? null : s.copiesField,
  );
  if (!context.mounted) return;
  showSnack(context, l.queueAdded);
  context.go('/printers/queue');
}
