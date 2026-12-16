import 'dart:convert';
import 'dart:io';

import 'package:sls_printing/sls_printing.dart';
import 'package:test/test.dart';

void main() {
  final lib = PresetLibrary.fromJson(
    jsonDecode(File('../../app/assets/printing/presets.json').readAsStringSync())
        as Map<String, Object?>,
  );

  test('built-in models are valid printers in every supported language', () {
    expect(lib.models, isNotEmpty);
    for (final m in lib.models) {
      PrinterInfo(
        id: m.id,
        displayName: m.name,
        model: m.name,
        language: m.language,
        transport: TransportKind.tcp,
        dpi: m.dpi,
        maxWidthDots: m.maxWidthDots,
        imageMemoryBytes: m.memoryKb * 1024,
      );
      expect([203, 300, 600], contains(m.dpi), reason: m.id);
    }
    expect(lib.models.map((m) => m.id).toSet().length, lib.models.length);
    for (final l in [
      PrinterLanguage.epl2,
      PrinterLanguage.zpl,
      PrinterLanguage.tspl,
      PrinterLanguage.escpos,
      PrinterLanguage.systemDriver,
    ]) {
      expect(lib.modelsFor(l), isNotEmpty, reason: l.name);
    }
    expect(lib.model('zebra_tlp2844')!.maxWidthDots, 832);
  });

  test('stocks parse; user stocks append and can replace a built-in id', () {
    expect(lib.stocks.first.id, 's_50x25');
    final user = LabelStockPreset(id: 's_50x25', name: 'mine', widthHmm: 5000, heightHmm: 3000);
    final extra = LabelStockPreset(
      id: 'u1',
      name: 'Jar lid',
      widthHmm: 6000,
      heightHmm: 6000,
      media: MediaType.blackMark,
      user: true,
    );
    final merged = lib.withUserStocks([user, extra]);
    expect(merged.stocks.where((s) => s.id == 's_50x25').single.name, 'mine');
    expect(merged.stocks.last.id, 'u1');
    final round = LabelStockPreset.fromJson(extra.toJson(), user: true);
    expect((round.media, round.widthHmm, round.user), (MediaType.blackMark, 6000, true));
    expect(
      () => LabelStockPreset(id: 'x', name: 'x', widthHmm: 50, heightHmm: 500),
      throwsArgumentError,
    );
  });
}
