import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:sls_core/sls_core.dart';

import '../../shared/logging/app_logger.dart';
import '../repositories/design_repository.dart';

enum AutosaveStatus { idle, pending, saving, saved, error }

/// Debounced, serialized autosave.
///
/// - [schedule] restarts a timer; only the latest document is written.
/// - Writes never overlap: a save requested while one is running is queued
///   and runs right after with the newest document.
/// - Each write is a single DB transaction (see [DesignRepository.save]).
/// - [flush] writes immediately (call on page exit / app pause).
/// - [maxWait]: while edits keep coming (a long drag), a save still happens
///   at least every 10 s instead of waiting for a pause.
class AutosaveController {
  AutosaveController(
    this._save, {
    this.debounce = const Duration(milliseconds: 800),
    this.maxWait = const Duration(seconds: 10),
  });

  final Future<int> Function(LabelDocument doc) _save;
  final Duration debounce;
  final Duration maxWait;
  DateTime? _firstPending;

  final ValueNotifier<AutosaveStatus> status = ValueNotifier(AutosaveStatus.idle);
  Object? lastError;

  Timer? _timer;
  LabelDocument? _pending;
  Future<void>? _running;
  bool _disposed = false;

  void schedule(LabelDocument doc) {
    if (_disposed) return;
    _pending = doc;
    status.value = AutosaveStatus.pending;
    final now = DateTime.now();
    final first = _firstPending ??= now;
    final left = maxWait - now.difference(first);
    _timer?.cancel();
    _timer = Timer(left < debounce ? (left.isNegative ? Duration.zero : left) : debounce, () {
      unawaited(_drain());
    });
  }

  Future<void> flush() async {
    _timer?.cancel();
    await _drain();
  }

  Future<void> _drain() async {
    if (_running != null) {
      await _running;
      if (_pending == null) return;
    }
    final doc = _pending;
    if (doc == null) return;
    _pending = null;
    _firstPending = null;
    final run = _write(doc);
    _running = run;
    await run;
    _running = null;
    if (_pending != null && !(_timer?.isActive ?? false)) await _drain();
  }

  Future<void> _write(LabelDocument doc) async {
    _set(AutosaveStatus.saving);
    try {
      await _save(doc);
      lastError = null;
      _set(_pending == null ? AutosaveStatus.saved : AutosaveStatus.pending);
    } catch (e, st) {
      lastError = e;
      AppLogger.instance.error('autosave failed', e, st);
      _set(AutosaveStatus.error);
    }
  }

  void _set(AutosaveStatus s) {
    if (!_disposed) status.value = s;
  }

  /// Flushes pending work, then releases resources.
  Future<void> dispose() async {
    await flush();
    _disposed = true;
    status.dispose();
  }
}
