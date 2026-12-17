import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:sls_core/sls_core.dart';
import 'package:sls_printing/sls_printing.dart';
import 'package:uuid/uuid.dart';

import '../../smart/application/smart_providers.dart';
import '../../../designsystem/components.dart';
import '../../../designsystem/surfaces.dart';
import '../../../designsystem/tokens.dart';
import '../../../shared/l10n/gen/app_localizations.dart';
import '../application/printer_discovery.dart';
import '../application/printer_draft.dart';
import '../application/printing_providers.dart';
import 'add_printer_stock.dart';
import 'print_feedback.dart';
import 'printer_language_ui.dart';
import '../../smart/presentation/help_button.dart';

/// Add printer, step 2: the suggestion with its confidence, every value
/// overridable (language, model preset, DPI, head width, memory, label stock
/// and size), then "Test & confirm": a calibration label in the chosen
/// language and "did it print correctly?" — yes saves the printer locked
/// (verified).
class AddPrinterConfigure extends ConsumerStatefulWidget {
  const AddPrinterConfigure({
    super.key,
    required this.initial,
    required this.onBack,
    required this.onDone,
  });
  final PrinterDraft initial;
  final VoidCallback onBack, onDone;

  @override
  ConsumerState<AddPrinterConfigure> createState() => _AddPrinterConfigureState();
}

class _AddPrinterConfigureState extends ConsumerState<AddPrinterConfigure> {
  late PrinterDraft _d = widget.initial;
  final _id = const Uuid().v4(), _profileId = const Uuid().v4();
  final _c = <String, TextEditingController>{};
  var _busy = false;

  TextEditingController c(String k) => _c.putIfAbsent(k, TextEditingController.new);

  @override
  void initState() {
    super.initState();
    _sync();
  }

  @override
  void dispose() {
    for (final x in _c.values) {
      x.dispose();
    }
    super.dispose();
  }

  /// Draft → text fields (after a preset changed several values).
  void _sync() {
    c('name').text = _d.name;
    c('maxDots').text = '${_d.maxWidthDots}';
    c('memKb').text = '${_d.memoryKb}';
    c('w').text = formatMm(Hmm(_d.widthHmm));
    c('h').text = formatMm(Hmm(_d.heightHmm));
    c('gap').text = formatMm(Hmm(_d.gapHmm));
  }

  /// Text fields → draft; null when a number is invalid.
  PrinterDraft? _read() {
    int? n(String k) => int.tryParse(normalizeDigits(c(k).text.trim()));
    final w = parseMm(c('w').text), h = parseMm(c('h').text), g = parseMm(c('gap').text);
    final dots = n('maxDots'), mem = n('memKb');
    if (w == null || h == null || g == null || dots == null || mem == null) return null;
    return _d.copyWith(
      name: c('name').text,
      maxWidthDots: dots,
      memoryKb: mem,
      widthHmm: w.value,
      heightHmm: h.value,
      gapHmm: g.value,
    );
  }

  Future<void> _finish({required bool test}) async {
    final l = AppLocalizations.of(context);
    final d = _read();
    if (d == null) return showSnack(context, l.invalidNumber);
    setState(() => _busy = true);
    try {
      final repo = ref.read(printerRepositoryProvider);
      final isDefault = (await repo.all()).isEmpty;
      final setup = d.toSetup(id: _id, profileId: _profileId, isDefault: isDefault);
      if (test) {
        if (!mounted) return;
        final ok = await testAndAsk(context, ref, setup);
        if (!ok) return;
        await repo.save(setup.copyWith(verifiedAt: DateTime.now()));
      } else {
        await repo.save(setup);
      }
      ref.read(guidanceMemoryProvider.notifier).master('printer');
      widget.onDone();
    } on Object catch (e) {
      if (mounted) showSnack(context, printErrorText(l, e));
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  Future<void> _saveStock() async {
    final l = AppLocalizations.of(context);
    final d = _read();
    if (d == null) return showSnack(context, l.invalidNumber);
    final stock = LabelStockPreset(
      id: 'u_${const Uuid().v4()}',
      name: '${formatMm(Hmm(d.widthHmm))} × ${formatMm(Hmm(d.heightHmm))} ${l.mm}',
      widthHmm: d.widthHmm,
      heightHmm: d.heightHmm,
      gapHmm: d.gapHmm,
      media: d.media,
      user: true,
    );
    await ref.read(presetRepositoryProvider).saveStock(stock);
    ref.invalidate(presetLibraryProvider);
    setState(() => _d = d.copyWith(stockPresetId: stock.id));
    if (mounted) showSnack(context, l.stockSaved);
  }

  Future<void> _deleteStock(String id) async {
    await ref.read(presetRepositoryProvider).deleteStock(id);
    ref.invalidate(presetLibraryProvider);
    setState(() => _d = _d.copyWith(clearStockPreset: true));
  }

  Widget _num(String k, String label) => Padding(
    padding: const EdgeInsets.only(bottom: SlsSpace.md),
    child: TextField(
      key: Key('cfg-$k'),
      controller: c(k),
      keyboardType: TextInputType.number,
      decoration: InputDecoration(labelText: label, border: const OutlineInputBorder()),
    ),
  );

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    final t = Theme.of(context).textTheme;
    final lib = ref.watch(presetLibraryProvider).value;
    final s = _d.suggestion;
    final models = lib?.modelsFor(_d.language) ?? const <PrinterModelPreset>[];
    final stocks = lib?.stocks ?? const <LabelStockPreset>[];
    final stock = stocks.where((x) => x.id == _d.stockPresetId).firstOrNull;
    return Scaffold(
      appBar: AppBar(
        leading: BackButton(onPressed: widget.onBack),
        title: Text(l.configureTitle),
        actions: const [HelpButton(screen: 'printers')],
      ),
      body: ListView(
        padding: const EdgeInsets.all(SlsSpace.xl),
        children: [
          SlsCard(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(_d.found.name, style: t.titleMedium),
                const SizedBox(height: SlsSpace.xs),
                Wrap(
                  spacing: SlsSpace.sm,
                  runSpacing: SlsSpace.xs,
                  children: [
                    SpecChip(l.suggestedLanguage(languageLabel(l, s.language))),
                    ConfidencePill(s),
                  ],
                ),
                if (s.noteFor(Localizations.localeOf(context).languageCode) case final note?) ...[
                  const SizedBox(height: SlsSpace.xs),
                  Text(note, style: t.bodySmall),
                ],
              ],
            ),
          ),
          const SizedBox(height: SlsSpace.lg),
          TextField(
            controller: c('name'),
            decoration: InputDecoration(
              labelText: l.printerName,
              border: const OutlineInputBorder(),
            ),
          ),
          formGap,
          LanguagePicker(
            value: _d.language,
            onChanged: (v) => setState(() => _d = _d.copyWith(language: v, clearModelPreset: true)),
          ),
          formGap,
          DropdownButtonFormField<String?>(
            key: ValueKey('model-${_d.language.name}-${_d.modelPresetId}'),
            initialValue: models.any((m) => m.id == _d.modelPresetId) ? _d.modelPresetId : null,
            decoration: InputDecoration(
              labelText: l.modelPreset,
              border: const OutlineInputBorder(),
            ),
            items: [
              DropdownMenuItem(value: null, child: Text(l.customValue)),
              for (final m in models) DropdownMenuItem(value: m.id, child: Text(m.name)),
            ],
            onChanged: (id) => setState(() {
              final m = id == null ? null : lib?.model(id);
              _d = m == null ? _d.copyWith(clearModelPreset: true) : (_read() ?? _d).applyModel(m);
              _sync();
            }),
          ),
          SectionHeader(l.dpi),
          SegmentedButton<int>(
            segments: const [
              ButtonSegment(value: 203, label: Text('203')),
              ButtonSegment(value: 300, label: Text('300')),
              ButtonSegment(value: 600, label: Text('600')),
            ],
            selected: {_d.dpi},
            onSelectionChanged: (v) => setState(() => _d = _d.copyWith(dpi: v.first)),
          ),
          formGap,
          _num('maxDots', l.maxWidthDots),
          _num('memKb', l.memoryKb),
          SectionHeader(l.stockPreset),
          StockPicker(
            stocks: stocks,
            selected: stock,
            onSelect: (x) => setState(() {
              _d = x == null ? _d.copyWith(clearStockPreset: true) : (_read() ?? _d).applyStock(x);
              _sync();
            }),
            onSave: _saveStock,
            onDelete: _deleteStock,
          ),
          formGap,
          Row(
            children: [
              Expanded(child: _num('w', l.labelWidthMm)),
              const SizedBox(width: SlsSpace.sm),
              Expanded(child: _num('h', l.labelHeightMm)),
              const SizedBox(width: SlsSpace.sm),
              Expanded(child: _num('gap', l.gapMm)),
            ],
          ),
          SegmentedButton<MediaType>(
            segments: [
              ButtonSegment(value: MediaType.gap, label: Text(l.mediaGap)),
              ButtonSegment(value: MediaType.blackMark, label: Text(l.mediaBlackMark)),
              ButtonSegment(value: MediaType.continuous, label: Text(l.mediaContinuous)),
            ],
            selected: {_d.media},
            onSelectionChanged: (v) => setState(() => _d = _d.copyWith(media: v.first)),
          ),
          const SizedBox(height: SlsSpace.xl),
          Wrap(
            spacing: SlsSpace.sm,
            runSpacing: SlsSpace.sm,
            alignment: WrapAlignment.end,
            children: [
              OutlinedButton(
                key: const Key('save-untested'),
                onPressed: _busy ? null : () => _finish(test: false),
                child: Text(l.saveWithoutTest),
              ),
              FilledButton.icon(
                key: const Key('test-confirm'),
                onPressed: _busy ? null : () => _finish(test: true),
                icon: const Icon(Icons.fact_check_outlined),
                label: Text(l.testAndConfirm),
              ),
            ],
          ),
        ],
      ),
    );
  }
}
