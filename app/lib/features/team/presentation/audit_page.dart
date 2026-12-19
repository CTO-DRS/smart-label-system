import 'dart:convert';
import 'dart:typed_data';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:intl/intl.dart' as intl;
import 'package:sls_team/sls_team.dart';

import '../../../app/providers.dart';
import '../../../data/db/database.dart';
import '../../../designsystem/components.dart';
import '../../../designsystem/tokens.dart';
import '../../../shared/files/file_access.dart';
import '../../../shared/l10n/gen/app_localizations.dart';

/// Print entries only, or everything.
class _PrintsOnly extends Notifier<bool> {
  @override
  bool build() => true;
  void set(bool v) => state = v;
}

final auditPrintsOnlyProvider = NotifierProvider.autoDispose<_PrintsOnly, bool>(_PrintsOnly.new);

final _auditProvider = FutureProvider.autoDispose<List<AuditLogData>>((ref) {
  final prints = ref.watch(auditPrintsOnlyProvider);
  return ref
      .watch(auditRepositoryProvider)
      .recent(limit: 2000, actionPrefix: prints ? 'print' : null);
});

/// «سجل التدقيق»: who did what and when (newest first); CSV export.
class AuditPage extends ConsumerWidget {
  const AuditPage({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l = AppLocalizations.of(context);
    final t = Theme.of(context).textTheme;
    final rows = ref.watch(_auditProvider).value ?? const <AuditLogData>[];
    final prints = ref.watch(auditPrintsOnlyProvider);
    final fmt = intl.DateFormat('yyyy-MM-dd HH:mm');
    return Scaffold(
      appBar: AppBar(
        title: Text(l.auditTitle),
        leading: IconButton(
          tooltip: MaterialLocalizations.of(context).backButtonTooltip,
          icon: const BackButtonIcon(),
          onPressed: () => context.canPop() ? context.pop() : context.go('/settings'),
        ),
        actions: [
          TextButton.icon(
            key: const Key('audit-export'),
            onPressed: rows.isEmpty ? null : () => _export(context, ref, rows),
            icon: const Icon(Icons.file_download_outlined),
            label: Text(l.auditExport),
          ),
        ],
      ),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(SlsSpace.lg, SlsSpace.md, SlsSpace.lg, 120),
        children: [
          Wrap(
            spacing: SlsSpace.sm,
            children: [
              ChoiceChip(
                key: const Key('audit-prints'),
                label: Text(l.auditPrintsOnly),
                selected: prints,
                onSelected: (_) => ref.read(auditPrintsOnlyProvider.notifier).set(true),
              ),
              ChoiceChip(
                key: const Key('audit-all'),
                label: Text(l.auditAll),
                selected: !prints,
                onSelected: (_) => ref.read(auditPrintsOnlyProvider.notifier).set(false),
              ),
            ],
          ),
          const SizedBox(height: SlsSpace.sm),
          if (rows.isEmpty) EmptyState(icon: Icons.receipt_long_outlined, message: l.auditEmpty),
          for (final r in rows)
            ListTile(
              dense: true,
              contentPadding: EdgeInsets.zero,
              leading: Icon(
                r.action.startsWith('print') ? Icons.print_outlined : Icons.history_rounded,
              ),
              title: Text('${_who(l, r.actor)} · ${auditActionText(l, r.action)}'),
              subtitle: Text(
                '\u2066${fmt.format(r.at.toLocal())}\u2069  ${_details(r)}',
                style: t.bodySmall,
                maxLines: 2,
                overflow: TextOverflow.ellipsis,
              ),
            ),
        ],
      ),
    );
  }

  static String _who(AppLocalizations l, String actor) =>
      actor == 'local_user' ? l.auditSingleUser : actor;

  static String _details(AuditLogData r) {
    final d = r.detailsJson;
    if (d == '{}') return r.entityId ?? '';
    return '\u2068$d\u2069';
  }

  Future<void> _export(BuildContext context, WidgetRef ref, List<AuditLogData> rows) async {
    final l = AppLocalizations.of(context);
    final csv = auditToCsv([
      for (final r in rows)
        AuditCsvRow(
          at: r.at,
          actor: r.actor,
          action: r.action,
          entity: r.entity,
          entityId: r.entityId,
          details: r.detailsJson,
        ),
    ]);
    final now = DateTime.now();
    try {
      final saved = await ref
          .read(fileAccessProvider)
          .save(
            suggestedName: 'sls-audit-${intl.DateFormat('yyyyMMdd-HHmm').format(now)}.csv',
            label: 'CSV',
            extensions: const ['csv'],
            bytes: Uint8List.fromList(utf8.encode(csv)),
            folder: 'exports',
          );
      await ref.read(auditRepositoryProvider).append('audit.export', 'audit', null, {
        'rows': rows.length,
      });
      if (saved != null && context.mounted) showSnack(context, l.exportedTo(saved.path));
    } on Object catch (e) {
      if (context.mounted) showSnack(context, l.operationFailed('$e'));
    }
  }
}

/// Arabic words for the common actions; others are shown as stored.
String auditActionText(AppLocalizations l, String a) => switch (a) {
  'print.done' => l.auditPrintDone,
  'print.failed' => l.auditPrintFailed,
  'print.approved' => l.auditPrintApproved,
  'team.sign_in' => l.auditSignIn,
  'team.sign_in.failed' => l.auditSignInFailed,
  'lan.job' => l.auditLanJob,
  'sync.apply' => l.auditSync,
  _ => a,
};

void showSnack(BuildContext context, String m) =>
    ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(m)));
