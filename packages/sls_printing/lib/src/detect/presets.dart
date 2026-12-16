import 'package:meta/meta.dart';

import '../model/printer_profile.dart';

/// A printer model the user can start from. Values come from vendor
/// datasheets and are editable after applying; none is verified on hardware
/// by this project (see docs/printing/PRINTER_SUPPORT_AR.md).
@immutable
class PrinterModelPreset {
  const PrinterModelPreset({
    required this.id,
    required this.name,
    required this.vendor,
    required this.language,
    required this.dpi,
    required this.maxWidthDots,
    required this.memoryKb,
    this.note,
  });

  factory PrinterModelPreset.fromJson(Map<String, Object?> j) => PrinterModelPreset(
    id: j['id']! as String,
    name: j['name']! as String,
    vendor: j['vendor']! as String,
    language: PrinterLanguage.values.byName(j['language']! as String),
    dpi: j['dpi']! as int,
    maxWidthDots: j['maxWidthDots']! as int,
    memoryKb: j['memoryKb']! as int,
    note: j['note'] as String?,
  );

  final String id, name, vendor;
  final PrinterLanguage language;
  final int dpi, maxWidthDots, memoryKb;
  final String? note;
}

/// A label stock (size, gap, sensing). [user] marks the user's own entries,
/// which are stored in settings and can be edited or deleted.
@immutable
class LabelStockPreset {
  LabelStockPreset({
    required this.id,
    required this.name,
    required this.widthHmm,
    required this.heightHmm,
    this.gapHmm = 300,
    this.media = MediaType.gap,
    this.user = false,
  }) {
    if (widthHmm < 100 || heightHmm < 100) throw ArgumentError('stock size');
    if (gapHmm < 0 || gapHmm > 2000) throw RangeError.range(gapHmm, 0, 2000, 'gapHmm');
  }

  factory LabelStockPreset.fromJson(Map<String, Object?> j, {bool user = false}) =>
      LabelStockPreset(
        id: j['id']! as String,
        name: j['name']! as String,
        widthHmm: j['widthHmm']! as int,
        heightHmm: j['heightHmm']! as int,
        gapHmm: (j['gapHmm'] as int?) ?? 300,
        media: MediaType.values.byName((j['media'] as String?) ?? 'gap'),
        user: user,
      );

  final String id, name;
  final int widthHmm, heightHmm, gapHmm;
  final MediaType media;
  final bool user;

  Map<String, Object?> toJson() => {
    'id': id,
    'name': name,
    'widthHmm': widthHmm,
    'heightHmm': heightHmm,
    'gapHmm': gapHmm,
    'media': media.name,
  };
}

/// Built-in models and stocks (asset `assets/printing/presets.json`) plus the
/// user's stocks.
@immutable
class PresetLibrary {
  PresetLibrary({required List<PrinterModelPreset> models, required List<LabelStockPreset> stocks})
    : models = List.unmodifiable(models),
      stocks = List.unmodifiable(stocks);

  factory PresetLibrary.fromJson(Map<String, Object?> j) => PresetLibrary(
    models: [
      for (final m in (j['models']! as List).cast<Map<String, Object?>>())
        PrinterModelPreset.fromJson(m),
    ],
    stocks: [
      for (final s in (j['stocks']! as List).cast<Map<String, Object?>>())
        LabelStockPreset.fromJson(s),
    ],
  );

  final List<PrinterModelPreset> models;
  final List<LabelStockPreset> stocks;

  /// Adds the user's stocks after the built-in ones (a user id that equals a
  /// built-in id replaces it).
  PresetLibrary withUserStocks(List<LabelStockPreset> user) {
    final ids = {for (final u in user) u.id};
    return PresetLibrary(
      models: models,
      stocks: [...stocks.where((s) => !ids.contains(s.id)), ...user],
    );
  }

  PrinterModelPreset? model(String id) {
    for (final m in models) {
      if (m.id == id) return m;
    }
    return null;
  }

  /// Models whose language is [l].
  List<PrinterModelPreset> modelsFor(PrinterLanguage l) =>
      models.where((m) => m.language == l).toList();
}
