import 'package:sls_printing/sls_printing.dart';

import '../../../data/repositories/printer_repository.dart';
import 'printer_discovery.dart';

/// The add-printer wizard's working copy: what was found, what was
/// suggested, and every value the user can override before testing.
class PrinterDraft {
  const PrinterDraft({
    required this.found,
    required this.suggestion,
    required this.name,
    required this.model,
    required this.language,
    required this.dpi,
    required this.maxWidthDots,
    required this.memoryKb,
    required this.widthHmm,
    required this.heightHmm,
    required this.gapHmm,
    required this.media,
    this.modelPresetId,
    this.stockPresetId,
  });

  /// Starts from the suggestion: the closest model preset for its language
  /// (same vendor first, then a generic one) and a fitting label stock.
  factory PrinterDraft.fromDiscovery(DiscoveredPrinter d, PresetLibrary lib) {
    final f = d.found, s = d.suggestion;
    final base = PrinterDraft(
      found: f,
      suggestion: s,
      name: f.name,
      model: f.driverName?.isNotEmpty == true ? f.driverName! : f.name,
      language: s.language,
      dpi: 203,
      maxWidthDots: 832,
      memoryKb: 256,
      widthHmm: 5000,
      heightHmm: 2500,
      gapHmm: 300,
      media: MediaType.gap,
    );
    final model = presetFor(lib, s.language, s.vendor);
    final withModel = model == null ? base : base.applyModel(model);
    final stock = defaultStockFor(lib, withModel);
    return stock == null ? withModel : withModel.applyStock(stock);
  }

  final FoundPrinter found;
  final PrinterSuggestion suggestion;
  final String name, model;
  final PrinterLanguage language;
  final int dpi, maxWidthDots, memoryKb, widthHmm, heightHmm, gapHmm;
  final MediaType media;
  final String? modelPresetId, stockPresetId;

  /// Whether the user changed the language from the suggestion.
  bool get overridden => language != suggestion.language;

  PrinterDraft copyWith({
    String? name,
    String? model,
    PrinterLanguage? language,
    int? dpi,
    int? maxWidthDots,
    int? memoryKb,
    int? widthHmm,
    int? heightHmm,
    int? gapHmm,
    MediaType? media,
    String? modelPresetId,
    String? stockPresetId,
    bool clearModelPreset = false,
    bool clearStockPreset = false,
  }) => PrinterDraft(
    found: found,
    suggestion: suggestion,
    name: name ?? this.name,
    model: model ?? this.model,
    language: language ?? this.language,
    dpi: dpi ?? this.dpi,
    maxWidthDots: maxWidthDots ?? this.maxWidthDots,
    memoryKb: memoryKb ?? this.memoryKb,
    widthHmm: widthHmm ?? this.widthHmm,
    heightHmm: heightHmm ?? this.heightHmm,
    gapHmm: gapHmm ?? this.gapHmm,
    media: media ?? this.media,
    modelPresetId: clearModelPreset ? null : (modelPresetId ?? this.modelPresetId),
    stockPresetId: clearStockPreset ? null : (stockPresetId ?? this.stockPresetId),
  );

  PrinterDraft applyModel(PrinterModelPreset m) => copyWith(
    model: m.name,
    language: m.language,
    dpi: m.dpi,
    maxWidthDots: m.maxWidthDots,
    memoryKb: m.memoryKb,
    modelPresetId: m.id,
  );

  PrinterDraft applyStock(LabelStockPreset s) => copyWith(
    widthHmm: s.widthHmm,
    heightHmm: s.heightHmm,
    gapHmm: s.gapHmm,
    media: s.media,
    stockPresetId: s.id,
  );

  /// The printer and profile to save. [verifiedAt] locks it.
  PrinterSetup toSetup({
    required String id,
    required String profileId,
    bool isDefault = true,
    DateTime? verifiedAt,
    String? detectedAs,
  }) {
    final (transport, params) = connectionFor(found, language);
    return PrinterSetup(
      PrinterInfo(
        id: id,
        displayName: name.trim().isEmpty ? found.name : name.trim(),
        model: model.trim().isEmpty ? found.name : model.trim(),
        language: language,
        transport: transport,
        transportParams: params,
        dpi: dpi,
        maxWidthDots: maxWidthDots,
        imageMemoryBytes: memoryKb * 1024,
      ),
      PrinterProfile(
        id: profileId,
        printerId: id,
        name: '${widthHmm / 100}×${heightHmm / 100} mm',
        media: media,
        widthHmm: widthHmm,
        heightHmm: heightHmm,
        gapHmm: gapHmm,
      ),
      isDefault: isDefault,
      verifiedAt: verifiedAt,
      detectedAs:
          detectedAs ??
          '${suggestion.source}:${suggestion.pattern ?? '-'}@'
              '${suggestion.confidence}${overridden ? ' (user: ${language.name})' : ''}',
      stockPresetId: stockPresetId,
    );
  }
}

/// Closest model preset: same language and vendor, else a generic one of the
/// language, else any of the language.
PrinterModelPreset? presetFor(PresetLibrary lib, PrinterLanguage l, String vendor) {
  final same = lib.modelsFor(l);
  if (same.isEmpty) return null;
  final v = vendor.toLowerCase();
  if (v.isNotEmpty) {
    for (final m in same) {
      if (m.vendor.toLowerCase() == v) return m;
    }
  }
  for (final m in same) {
    if (m.vendor == 'Generic') return m;
  }
  return same.first;
}

/// A stock that fits the head: receipts for ESC/POS, 62 mm for Brother,
/// otherwise 50 × 25 mm.
LabelStockPreset? defaultStockFor(PresetLibrary lib, PrinterDraft d) {
  String want;
  if (d.language == PrinterLanguage.escpos) {
    want = d.maxWidthDots <= 384 ? 's_rcpt58' : 's_rcpt80';
  } else if (d.suggestion.vendor == 'Brother') {
    want = 's_dk22205';
  } else if (d.suggestion.vendor == 'DYMO') {
    want = 's_dymo11354';
  } else {
    want = 's_50x25';
  }
  for (final s in lib.stocks) {
    if (s.id == want) return s;
  }
  return lib.stocks.isEmpty ? null : lib.stocks.first;
}
