import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../app/providers.dart';
import '../../../shared/l10n/gen/app_localizations.dart';
import '../../printing/application/printing_providers.dart';
import 'home_providers.dart';

/// The design of the newest print job that still exists (live, for Home).
final lastPrintedDesignProvider = Provider.autoDispose<String?>((ref) {
  final jobs = ref.watch(printJobsProvider).value ?? const [];
  final live = {for (final d in ref.watch(recentDesignsProvider).value ?? const []) d.id};
  return jobs.map((j) => j.designId).where(live.contains).firstOrNull;
});

/// Same, read once from the database (palette and Ctrl+P).
Future<String?> lastPrintedDesignId(WidgetRef ref) async {
  final jobs = await ref.read(printJobRepositoryProvider).watchRecent(limit: 20).first;
  final designs = ref.read(designRepositoryProvider);
  for (final j in jobs) {
    if (await designs.load(j.designId) != null) return j.designId;
  }
  return null;
}

/// «اطبع آخر ملصق»: opens the print page of the last printed label.
Future<void> printLastLabel(BuildContext context, WidgetRef ref) async {
  final l = AppLocalizations.of(context);
  final id = await lastPrintedDesignId(ref);
  if (!context.mounted) return;
  if (id == null) {
    ScaffoldMessenger.maybeOf(context)?.showSnackBar(SnackBar(content: Text(l.printLastNone)));
    return;
  }
  context.push('/print/$id');
}
