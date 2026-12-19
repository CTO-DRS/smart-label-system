import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:sls_assistant/sls_assistant.dart';

import '../../app/router.dart';
import '../../designsystem/components.dart';
import '../../designsystem/surfaces.dart';
import '../../designsystem/tokens.dart';
import '../../shared/l10n/gen/app_localizations.dart';
import 'batch_dialog.dart';
import 'expiry_providers.dart';

/// «تواريخ الانتهاء» at /expiry: expired and expiring-soon batches, the
/// lead time, «افحص الآن» and adding a batch. The list is the alert on
/// Windows; on Android the same check also raises notifications.
class ExpiryPage extends ConsumerWidget {
  const ExpiryPage({super.key});

  static const leadChoices = [0, 1, 3, 7, 14, 30];

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l = AppLocalizations.of(context);
    final batches = ref.watch(expiryBatchesProvider).value;
    final lead = ref.watch(expiryLeadProvider).value ?? 7;
    final today = ref.watch(expiryClockProvider)();
    final report = batches == null ? null : expiryReport(batches, today, leadDays: lead);
    final expired = [...?report?.where((e) => e.state == ExpiryState.expired)];
    final soon = [...?report?.where((e) => e.state == ExpiryState.soon)];
    final android = ref.watch(expiryAlertsProvider).supported;
    return Scaffold(
      appBar: AppBar(
        title: Text(l.expiryTitle),
        leading: IconButton(
          tooltip: MaterialLocalizations.of(context).backButtonTooltip,
          icon: const BackButtonIcon(),
          onPressed: () => context.canPop() ? context.pop() : context.go(Routes.library),
        ),
        actions: [
          TextButton.icon(
            key: const Key('expiry-check'),
            onPressed: () => _check(context, ref),
            icon: const Icon(Icons.notifications_active_outlined),
            label: Text(l.expiryCheckNow),
          ),
        ],
      ),
      // Phone: lift the button above the shell's floating bottom bar.
      floatingActionButton: Padding(
        padding: EdgeInsets.only(
          bottom: MediaQuery.sizeOf(context).width < SlsBreakpoints.wide ? 84 : 0,
        ),
        child: FloatingActionButton.extended(
          key: const Key('expiry-add'),
          onPressed: () => showBatchDialog(context, ref),
          icon: const Icon(Icons.add_rounded),
          label: Text(l.expiryAddBatch),
        ),
      ),
      body: report == null
          ? const Center(child: CircularProgressIndicator())
          : ListView(
              padding: const EdgeInsets.fromLTRB(SlsSpace.lg, SlsSpace.md, SlsSpace.lg, 120),
              children: [
                SlsCard(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          Expanded(child: Text(l.expiryLead)),
                          DropdownButton<int>(
                            key: const Key('expiry-lead'),
                            value: leadChoices.contains(lead) ? lead : 7,
                            items: [
                              for (final d in leadChoices)
                                DropdownMenuItem(value: d, child: Text(l.expiryLeadDays(d))),
                            ],
                            onChanged: (d) async {
                              if (d == null) return;
                              await ref.read(expiryRepositoryProvider).setLeadDays(d);
                              ref.invalidate(expiryLeadProvider);
                            },
                          ),
                        ],
                      ),
                      const SizedBox(height: SlsSpace.xs),
                      Text(
                        android ? l.expiryNoteAndroid : l.expiryNoteInApp,
                        style: Theme.of(context).textTheme.bodySmall,
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: SlsSpace.md),
                if (expired.isEmpty && soon.isEmpty)
                  EmptyState(icon: Icons.event_available_rounded, message: l.expiryEmpty),
                if (expired.isNotEmpty) ...[
                  SectionHeader(l.expiryExpired(expired.length)),
                  for (final e in expired) _BatchTile(entry: e),
                ],
                if (soon.isNotEmpty) ...[
                  SectionHeader(l.expirySoon(soon.length)),
                  for (final e in soon) _BatchTile(entry: e),
                ],
                if (batches!.length > report.length)
                  Padding(
                    padding: const EdgeInsets.only(top: SlsSpace.md),
                    child: Text(
                      l.expiryOkCount(batches.length - report.length),
                      style: Theme.of(context).textTheme.bodySmall,
                    ),
                  ),
              ],
            ),
    );
  }

  Future<void> _check(BuildContext context, WidgetRef ref) async {
    final l = AppLocalizations.of(context);
    final r = await runExpiryCheck(
      repo: ref.read(expiryRepositoryProvider),
      alerts: ref.read(expiryAlertsProvider),
      now: ref.read(expiryClockProvider)(),
      l: l,
    );
    if (!context.mounted) return;
    final msg = r.permissionDenied
        ? l.expiryPermissionDenied
        : r.notified > 0
        ? l.expiryNotified(r.notified)
        : r.due > 0
        ? l.expiryDueInApp(r.due)
        : l.expiryNothingNew;
    ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(msg)));
  }
}

class _BatchTile extends ConsumerWidget {
  const _BatchTile({required this.entry});
  final ExpiryEntry entry;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l = AppLocalizations.of(context);
    final b = entry.batch;
    final expired = entry.state == ExpiryState.expired;
    final color = expired ? Theme.of(context).colorScheme.error : SlsColors.amber;
    final when = entry.daysLeft < 0
        ? l.expiryDaysAgo(-entry.daysLeft)
        : entry.daysLeft == 0
        ? l.expiryToday
        : l.expiryDaysLeft(entry.daysLeft);
    return Card(
      child: ListTile(
        key: Key('batch-${b.id}'),
        leading: IconBadge(
          expired ? Icons.event_busy_rounded : Icons.schedule_rounded,
          color: color,
          size: 40,
        ),
        title: Text(b.productName, maxLines: 1, overflow: TextOverflow.ellipsis),
        subtitle: Text(
          [
            '\u2066${expiryDate(b.expiry)}\u2069',
            [
              if (b.batch != null) '${l.expiryBatchNo}:\u00A0\u2066${b.batch}\u2069',
              if (b.quantity != null) l.expiryQty(b.quantity!),
            ].join(' · '),
          ].where((s) => s.isNotEmpty).join('\n'),
          maxLines: 3,
          overflow: TextOverflow.ellipsis,
        ),
        trailing: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            StatusPill(label: when, color: color),
            IconButton(
              key: Key('batch-delete-${b.id}'),
              tooltip: l.delete,
              icon: const Icon(Icons.delete_outline_rounded),
              onPressed: () => ref.read(expiryRepositoryProvider).delete(b.id),
            ),
          ],
        ),
      ),
    );
  }
}
