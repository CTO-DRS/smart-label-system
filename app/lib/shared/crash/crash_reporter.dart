import 'dart:io';

import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../app/version.dart';
import '../logging/app_logger.dart';
import 'crash_scrubber.dart';
import 'crash_store.dart';

/// Local crash reports (ADR 0019): uncaught errors are scrubbed and kept in
/// a rotating on-device log of the last 20. No network, no SDK; the user
/// decides whether to save or copy one. [enabled] is the opt-out switch.
class CrashReporter {
  CrashReporter(this.store, {this.enabled = true, DateTime Function()? clock, String? platform})
    : _now = clock ?? DateTime.now,
      _platform = platform ?? _platformName();

  final CrashStore store;
  bool enabled;
  final DateTime Function() _now;
  final String _platform;

  static const settingsKey = 'crash.enabled';
  static const maxStackLines = 40;
  static const maxMessageChars = 1000;

  static String _platformName() {
    if (kIsWeb) return 'web';
    return '${Platform.operatingSystem} ${Platform.operatingSystemVersion.split(' ').first}';
  }

  /// Stores one report unless switched off. Returns whether it was stored.
  bool record(Object error, StackTrace? stack, {required String source}) {
    if (!enabled) return false;
    try {
      var msg = scrubCrashText('$error');
      if (msg.length > maxMessageChars) msg = '${msg.substring(0, maxMessageChars)}…';
      final lines = (stack ?? StackTrace.empty).toString().split('\n');
      store.add(
        CrashReport(
          at: _now().toUtc(),
          source: source,
          type: error.runtimeType.toString(),
          message: msg,
          stack: scrubCrashText(lines.take(maxStackLines).join('\n')).trimRight(),
          appVersion: appVersion,
          platform: _platform,
        ),
      );
      return true;
    } on Object {
      return false;
    }
  }

  /// Hooks Flutter framework errors and errors that reach the platform
  /// dispatcher (async errors outside any zone handler).
  void install() {
    final previous = FlutterError.onError;
    FlutterError.onError = (d) {
      AppLogger.instance.error('flutter error', d.exception, d.stack);
      if (!d.silent) record(d.exception, d.stack, source: 'flutter');
      (previous ?? FlutterError.presentError)(d);
    };
    PlatformDispatcher.instance.onError = (e, st) {
      AppLogger.instance.error('uncaught (platform)', e, st);
      record(e, st, source: 'platform');
      return true;
    };
  }
}

/// Overridden in bootstrap with a file store; in-memory in tests.
final crashReporterProvider = Provider<CrashReporter>(
  (ref) => CrashReporter(MemoryCrashStore()),
);

/// The stored reports; invalidate after clearing.
final crashReportsProvider = Provider.autoDispose<List<CrashReport>>(
  (ref) => ref.watch(crashReporterProvider).store.load(),
);
