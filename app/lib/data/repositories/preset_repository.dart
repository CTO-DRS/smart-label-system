import 'package:sls_printing/sls_printing.dart';

import 'settings_repository.dart';

/// The user's own label stocks, kept in settings as a JSON list next to the
/// built-in presets (which ship as an asset and are read-only).
class PresetRepository {
  PresetRepository(this._settings);
  final SettingsRepository _settings;

  static const userStocksKey = 'printing.user_stocks';

  Future<List<LabelStockPreset>> userStocks() async {
    final raw = await _settings.read(userStocksKey);
    if (raw is! List) return const [];
    final out = <LabelStockPreset>[];
    for (final e in raw) {
      try {
        out.add(LabelStockPreset.fromJson((e as Map).cast<String, Object?>(), user: true));
      } on Object {
        // A corrupt entry is skipped, not fatal.
      }
    }
    return out;
  }

  /// Adds or replaces (same id) a user stock.
  Future<void> saveStock(LabelStockPreset s) async {
    final list = [...(await userStocks()).where((x) => x.id != s.id), s];
    await _settings.write(userStocksKey, [for (final x in list) x.toJson()]);
  }

  Future<void> deleteStock(String id) async {
    final list = (await userStocks()).where((x) => x.id != id).toList();
    await _settings.write(userStocksKey, [for (final x in list) x.toJson()]);
  }
}
