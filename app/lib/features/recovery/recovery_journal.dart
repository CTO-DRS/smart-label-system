import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:sls_core/sls_core.dart';

import '../../app/providers.dart';
import '../../data/repositories/design_repository.dart';
import '../../data/repositories/settings_repository.dart';

/// An edit that was made but may not have reached the designs table.
@immutable
class RecoveryEntry {
  const RecoveryEntry({required this.document, required this.at});
  final LabelDocument document;
  final DateTime at;
}

/// Crash-recovery journal. The editor records the newest document here a
/// moment after every change (one settings row, no revision) and clears it
/// once autosave has stored that same document. A journal left behind at the
/// next launch means the app closed in between («استعادة آخر تعديل غير
/// محفوظ؟»).
class RecoveryJournal {
  RecoveryJournal(this._settings, this._designs, {this.delay = const Duration(milliseconds: 300)});
  final SettingsRepository _settings;
  final DesignRepository _designs;
  final Duration delay;
  static const _codec = DocumentCodec();

  Timer? _timer;
  LabelDocument? _pending;

  void record(LabelDocument doc) {
    _pending = doc;
    _timer ??= Timer(delay, () => unawaited(flush()));
  }

  Future<void> flush() async {
    _timer?.cancel();
    _timer = null;
    final d = _pending;
    _pending = null;
    if (d == null) return;
    await _settings.write(SettingsRepository.recovery, {
      'json': _codec.encode(d),
      'at': DateTime.now().toUtc().toIso8601String(),
    });
  }

  /// Called after autosave stored [doc]; clears the journal when nothing
  /// newer is waiting.
  Future<void> saved(LabelDocument doc) async {
    if (_pending != null && !identical(_pending, doc)) return;
    _timer?.cancel();
    _timer = null;
    _pending = null;
    await clear();
  }

  Future<void> clear() => _settings.write(SettingsRepository.recovery, null);

  /// The journal entry, if it differs from what the database holds.
  Future<RecoveryEntry?> pending() async {
    final v = await _settings.read(SettingsRepository.recovery);
    if (v is! Map || v['json'] is! String) return null;
    try {
      final doc = _codec.decode(v['json'] as String);
      final stored = await _designs.load(doc.id);
      if (stored != null && _codec.encode(stored) == v['json']) {
        await clear();
        return null;
      }
      final at = DateTime.tryParse('${v['at']}')?.toLocal() ?? DateTime.now();
      return RecoveryEntry(document: doc, at: at);
    } on Object {
      await clear(); // unreadable journal: nothing to restore
      return null;
    }
  }

  /// Writes the journaled document back as a new revision.
  Future<String> restore(RecoveryEntry e) async {
    await _designs.save(e.document, reason: RevisionReason.restore);
    await clear();
    return e.document.id;
  }

  void dispose() => _timer?.cancel();
}

final recoveryJournalProvider = Provider<RecoveryJournal>((ref) {
  final j = RecoveryJournal(
    ref.watch(settingsRepositoryProvider),
    ref.watch(designRepositoryProvider),
  );
  ref.onDispose(j.dispose);
  return j;
});

/// Checked once per launch (Home shows the banner).
final pendingRecoveryProvider = FutureProvider<RecoveryEntry?>(
  (ref) => ref.read(recoveryJournalProvider).pending(),
);
