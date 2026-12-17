import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../app/providers.dart';
import '../../data/repositories/settings_repository.dart';

enum RecentKind { design, data, image }

@immutable
class RecentFile {
  const RecentFile({required this.path, required this.name, required this.kind, required this.at});
  final String path, name;
  final RecentKind kind;
  final DateTime at;

  Map<String, Object?> toJson() => {
    'path': path,
    'name': name,
    'kind': kind.name,
    'at': at.toUtc().toIso8601String(),
  };

  static RecentFile? fromJson(Object? j) {
    if (j is! Map) return null;
    final path = j['path'], name = j['name'], at = DateTime.tryParse('${j['at']}');
    if (path is! String || name is! String || at == null) return null;
    final kind = RecentKind.values.where((k) => k.name == j['kind']).firstOrNull;
    return RecentFile(path: path, name: name, kind: kind ?? RecentKind.data, at: at.toLocal());
  }
}

/// Files the user opened or dropped (newest first, at most [max]), stored
/// in settings. Only files with a real path are kept (Android pickers often
/// give none).
class RecentFilesController extends AsyncNotifier<List<RecentFile>> {
  static const max = 10;
  SettingsRepository get _repo => ref.read(settingsRepositoryProvider);

  @override
  Future<List<RecentFile>> build() async {
    final v = await _repo.read(SettingsRepository.recentFiles);
    return [
      if (v is List)
        for (final j in v) ?RecentFile.fromJson(j),
    ];
  }

  Future<void> _save(List<RecentFile> list) async {
    state = AsyncData(list);
    await _repo.write(SettingsRepository.recentFiles, [for (final f in list) f.toJson()]);
  }

  Future<void> add(String path, String name, RecentKind kind, {DateTime? at}) async {
    final cur = state.value ?? await future;
    final f = RecentFile(path: path, name: name, kind: kind, at: at ?? DateTime.now());
    await _save([f, ...cur.where((x) => x.path != path)].take(max).toList());
  }

  Future<void> remove(String path) async {
    final cur = state.value ?? await future;
    await _save(cur.where((x) => x.path != path).toList());
  }
}

final recentFilesProvider = AsyncNotifierProvider<RecentFilesController, List<RecentFile>>(
  RecentFilesController.new,
);
