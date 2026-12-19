import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart' as intl;
import 'package:sls_assistant/sls_assistant.dart';

import '../../app/providers.dart';
import '../../data/db/database.dart';
import '../../data/repositories/audit_repository.dart';
import '../../data/repositories/settings_repository.dart';
import '../../shared/l10n/gen/app_localizations.dart';
import 'expiry_alerts.dart';
import 'expiry_repository.dart';

final expiryRepositoryProvider = Provider<ExpiryRepository>(
  (ref) => ExpiryRepository(
    ref.watch(databaseProvider),
    ref.watch(auditRepositoryProvider),
    ref.watch(settingsRepositoryProvider),
  ),
);

/// System notifications on Android, the in-app list elsewhere (tests
/// override it with a fake).
final expiryAlertsProvider = Provider<ExpiryAlerts>((ref) => platformExpiryAlerts());

final expiryClockProvider = Provider<DateTime Function()>((ref) => DateTime.now);

final expiryBatchesProvider = StreamProvider.autoDispose<List<ExpiryBatch>>(
  (ref) => ref.watch(expiryRepositoryProvider).watch(),
);

final expiryLeadProvider = FutureProvider.autoDispose<int>(
  (ref) => ref.watch(expiryRepositoryProvider).leadDays(),
);

/// What one check did.
typedef ExpiryCheckResult = ({int due, int notified, bool permissionDenied});

String expiryDate(DateTime d) => intl.DateFormat('yyyy-MM-dd').format(d);

/// Title and body of the notice for [n] in the app's language.
ExpiryAlert alertFor(AppLocalizations l, ExpiryNotice n) {
  final e = n.entry, b = e.batch;
  final title = e.state == ExpiryState.expired
      ? l.expiryNoticeExpired(b.productName)
      : l.expiryNoticeSoon(b.productName);
  final when = e.daysLeft < 0
      ? l.expiryDaysAgo(-e.daysLeft)
      : e.daysLeft == 0
      ? l.expiryToday
      : l.expiryDaysLeft(e.daysLeft);
  final batch = b.batch == null ? '' : '${l.expiryBatchNo}:\u00A0${b.batch} · ';
  return (
    id: n.key.hashCode & 0x7fffffff,
    title: title,
    body: '$batch\u2066${expiryDate(b.expiry)}\u2069 · $when',
  );
}

/// The check run at launch and by «افحص الآن»: notices not shown before
/// are raised as notifications where supported (Android, permission
/// granted) and remembered; otherwise they stay in the in-app list only.
Future<ExpiryCheckResult> runExpiryCheck({
  required ExpiryRepository repo,
  required ExpiryAlerts alerts,
  required DateTime now,
  required AppLocalizations l,
}) async {
  final batches = await repo.all();
  final due = dueNotices(
    batches,
    now,
    leadDays: await repo.leadDays(),
    alreadySent: await repo.sentKeys(),
  );
  if (due.isEmpty || !alerts.supported) {
    return (due: due.length, notified: 0, permissionDenied: false);
  }
  if (!await alerts.ensurePermission()) {
    return (due: due.length, notified: 0, permissionDenied: true);
  }
  await alerts.show([for (final n in due) alertFor(l, n)]);
  await repo.markSent([for (final n in due) n.key], batches);
  return (due: due.length, notified: due.length, permissionDenied: false);
}

/// Launch check from bootstrap (no widget tree yet). Errors are swallowed:
/// a failed check must never stop the app from starting.
Future<void> launchExpiryCheck(AppDatabase db, Locale? locale) async {
  try {
    final audit = AuditRepository(db);
    await runExpiryCheck(
      repo: ExpiryRepository(db, audit, SettingsRepository(db)),
      alerts: platformExpiryAlerts(),
      now: DateTime.now(),
      l: lookupAppLocalizations(locale ?? const Locale('ar')),
    );
  } on Object {
    // Shown again by the next check or on the expiry page.
  }
}
