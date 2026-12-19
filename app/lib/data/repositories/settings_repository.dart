import 'dart:convert';

import '../db/database.dart';

/// Key/value app settings stored as JSON.
class SettingsRepository {
  SettingsRepository(this._db);
  final AppDatabase _db;

  static const themeMode = 'ui.theme_mode'; // system | light | dark
  static const locale = 'ui.locale'; // ar | en
  static const gridVisible = 'editor.grid_visible';
  static const snapEnabled = 'editor.snap_enabled';
  static const units = 'ui.units'; // mm | inch
  static const offLookup = 'scan.off_lookup'; // bool, default off
  static const recentFiles = 'files.recent'; // [{path, name, kind, at}]
  static const recovery = 'editor.recovery'; // {designId, name, json, at}
  static const lanHost = 'lan.host_enabled'; // bool, default off
  static const lanPort = 'lan.host_port'; // int, default 8787
  static const highContrast = 'a11y.high_contrast'; // bool, default off
  static const textScale = 'a11y.text_scale'; // 0 = system, else 1.0..2.0

  Future<Object?> read(String key) async {
    final row = await (_db.select(_db.settings)..where((s) => s.key.equals(key))).getSingleOrNull();
    if (row == null) return null;
    try {
      return jsonDecode(row.valueJson);
    } on FormatException {
      return null; // corrupt value behaves as unset
    }
  }

  Future<String?> readString(String key) async {
    final v = await read(key);
    return v is String ? v : null;
  }

  Future<bool?> readBool(String key) async {
    final v = await read(key);
    return v is bool ? v : null;
  }

  Future<void> write(String key, Object? value) => _db
      .into(_db.settings)
      .insertOnConflictUpdate(SettingsCompanion.insert(key: key, valueJson: jsonEncode(value)));
}
