import 'dart:convert';

import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:sls_assistant/sls_assistant.dart';

import '../../../app/providers.dart';
import '../../../data/repositories/design_repository.dart';
import '../../../data/repositories/settings_repository.dart';
import '../../data/application/data_import_service.dart';
import '../../home/application/home_providers.dart';
import '../../library/application/library_providers.dart';
import '../../printing/application/printing_providers.dart';

Future<Map<String, Object?>> _json(String name) async =>
    (jsonDecode(await rootBundle.loadString('assets/smart/$name', cache: false)) as Map)
        .cast<String, Object?>();

/// The wizard's branching questions (`assets/smart/questions.json`).
final questionGraphProvider = FutureProvider<QuestionGraph>(
  (ref) async => QuestionGraph.fromJson(await _json('questions.json')),
);

final guidanceEngineProvider = FutureProvider<GuidanceEngine>(
  (ref) async => GuidanceEngine.fromJson(await _json('guidance_rules.json')),
);

final helpCenterProvider = FutureProvider<HelpCenter>(
  (ref) async => HelpCenter.fromJson(await _json('help_ar_en.json')),
);

abstract final class SmartKeys {
  static const memory = 'guidance.memory';
  static const lastWizard = 'wizard.last_answers';
}

/// Guidance memory (dismissals, mastery, tour, mode), persisted as JSON.
class GuidanceMemoryController extends AsyncNotifier<GuidanceMemory> {
  SettingsRepository get _repo => ref.read(settingsRepositoryProvider);

  @override
  Future<GuidanceMemory> build() async {
    final v = await _repo.read(SmartKeys.memory);
    return v is Map ? GuidanceMemory.fromJson(v.cast<String, Object?>()) : const GuidanceMemory();
  }

  Future<void> _set(GuidanceMemory Function(GuidanceMemory) f) async {
    final next = f(state.value ?? await future);
    state = AsyncData(next);
    await _repo.write(SmartKeys.memory, next.toJson());
  }

  Future<void> dismiss(String id) => _set((m) => m.dismiss(id));
  Future<void> master(String key) => _set((m) => m.recordMastery(key));
  Future<void> tourSeen() => _set((m) => m.markTourSeen());
  Future<void> setExpert(bool v) => _set((m) => m.withExpert(v));
  Future<void> resetTips() => _set((m) => m.resetTips());
}

final guidanceMemoryProvider = AsyncNotifierProvider<GuidanceMemoryController, GuidanceMemory>(
  GuidanceMemoryController.new,
);

/// Facts about the whole app for Home («الخطوة التالية» and the checklist).
/// `null` until every source has loaded, so nothing flashes.
final homeFactsProvider = Provider<Map<String, Object?>?>((ref) {
  final printers = ref.watch(printersProvider).value;
  final designs = ref.watch(recentDesignsProvider).value;
  final jobs = ref.watch(printJobsProvider).value;
  final sources = ref.watch(dataSourcesProvider).value;
  if (printers == null || designs == null || jobs == null || sources == null) return null;
  final def = printers.where((p) => p.isDefault).firstOrNull ?? printers.firstOrNull;
  final products = ref.watch(productsProvider('')).value;
  final live = {for (final d in designs) d.id};
  return {
    Facts.screen: 'home',
    Facts.products: products?.length,
    Facts.keyboard: const {
      TargetPlatform.windows,
      TargetPlatform.linux,
      TargetPlatform.macOS,
    }.contains(defaultTargetPlatform),
    Facts.lastPrinted: jobs.any((j) => live.contains(j.designId)),
    Facts.printers: printers.length,
    Facts.printerVerified: def?.isVerified ?? false,
    Facts.printerLanguage: def?.info.language.name,
    Facts.designs: designs.length,
    Facts.printed: jobs.length,
    Facts.dataImported: sources.isNotEmpty,
    Facts.manualRepeats: manualRepeatCount([
      for (final d in designs)
        if (d.document != null) d.document!,
    ]),
  };
});

/// The default printer's language, DPI and loaded stock (hmm), for document
/// facts (Arabic-as-bitmap, oversize) in the editor, print and wizard.
final printerFactsProvider = Provider<({String? language, int dpi, int? w, int? h})>((ref) {
  final printers = ref.watch(printersProvider).value ?? const [];
  final def = printers.where((p) => p.isDefault).firstOrNull ?? printers.firstOrNull;
  if (def == null) return (language: null, dpi: 203, w: null, h: null);
  return (
    language: def.info.language.name,
    dpi: def.info.dpi,
    w: def.profile.widthHmm,
    h: def.profile.heightHmm,
  );
});

final userTemplatesProvider = StreamProvider.autoDispose<List<DesignSummary>>(
  (ref) => ref.watch(designRepositoryProvider).watchTemplates(),
);

/// The answers of the last finished wizard (for `remember` questions).
final lastWizardAnswersProvider = FutureProvider.autoDispose<Map<String, Object?>>((ref) async {
  final v = await ref.read(settingsRepositoryProvider).read(SmartKeys.lastWizard);
  return v is Map ? v.cast<String, Object?>() : const {};
});
