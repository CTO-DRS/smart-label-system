import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:sls_assistant/sls_assistant.dart';
import 'package:sls_core/sls_core.dart';
import 'package:uuid/uuid.dart';

import '../../designsystem/label_preview.dart';
import '../../designsystem/tokens.dart';
import '../../shared/l10n/gen/app_localizations.dart';
import '../designs/design_service.dart';
import 'ocr_engine.dart';
import 'ocr_engine_card.dart';
import 'photo_text_reader.dart';

/// Label sizes offered for the new design (mm).
const ocrSizes = [(40, 30), (50, 30), (58, 40), (100, 50), (100, 150)];

/// «من صورة» (Android): take or pick a photo → recognised text blocks and
/// bar codes → a new design at the chosen size → the editor, for review.
class OcrPage extends ConsumerStatefulWidget {
  const OcrPage({super.key});

  @override
  ConsumerState<OcrPage> createState() => _OcrPageState();
}

class _OcrPageState extends ConsumerState<OcrPage> {
  var _size = ocrSizes[1];
  OcrScan? _scan;
  OcrMapResult? _result;
  var _busy = false;
  String? _error;

  void _map() {
    final s = _scan;
    if (s == null) return;
    final l = AppLocalizations.of(context);
    setState(() {
      _result = mapOcrToLabel(
        s,
        id: _result?.document.id ?? const Uuid().v4(),
        widthHmm: _size.$1 * 100,
        heightHmm: _size.$2 * 100,
        name: l.ocrDesignName,
      );
    });
  }

  OcrEngine get _engine => resolveOcrEngine(
    ref.read(ocrEngineChoiceProvider).value ?? OcrEngineChoice.auto,
    packInstalled: ref.read(ocrPackStateProvider).value == OcrPackState.installed,
    supported: ref.read(tesseractSupportedProvider),
  );

  Future<void> _take(bool camera) async {
    final reader = _engine == OcrEngine.tesseract
        ? await ref.read(tesseractReaderProvider.future)
        : ref.read(photoTextReaderProvider);
    final path = await reader.pick(camera: camera);
    if (path == null || !mounted) return;
    setState(() {
      _busy = true;
      _error = null;
    });
    try {
      _scan = await reader.read(path);
      if (mounted) _map();
    } on Object catch (e) {
      if (mounted) setState(() => _error = AppLocalizations.of(context).operationFailed('$e'));
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  Future<void> _open() async {
    final id = await ref.read(designServiceProvider).createDocument(_result!.document);
    if (mounted) context.go('/editor/$id');
  }

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    final t = Theme.of(context).textTheme;
    final c = Theme.of(context).colorScheme;
    final r = _result;
    ref.watch(ocrEngineChoiceProvider);
    ref.watch(ocrPackStateProvider);
    final arabic = _engine == OcrEngine.tesseract;
    return Scaffold(
      appBar: AppBar(
        title: Text(l.ocrTitle),
        leading: IconButton(
          tooltip: MaterialLocalizations.of(context).backButtonTooltip,
          icon: const BackButtonIcon(),
          onPressed: () => context.go('/'),
        ),
      ),
      body: ListView(
        padding: const EdgeInsets.all(SlsSpace.xl),
        children: [
          Container(
            key: Key(arabic ? 'ocr-arabic-note' : 'ocr-latin-note'),
            padding: const EdgeInsets.all(SlsSpace.md),
            decoration: BoxDecoration(
              color: c.tertiaryContainer,
              borderRadius: BorderRadius.circular(SlsRadius.md),
            ),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Icon(Icons.translate_rounded, color: c.onTertiaryContainer),
                const SizedBox(width: SlsSpace.sm),
                Expanded(
                  child: Text(
                    arabic ? l.ocrTesseractNote : l.ocrLatinOnly,
                    style: t.bodyMedium?.copyWith(color: c.onTertiaryContainer),
                  ),
                ),
              ],
            ),
          ),
          if (ref.watch(tesseractSupportedProvider)) ...[
            const SizedBox(height: SlsSpace.md),
            const OcrEngineCard(),
          ],
          const SizedBox(height: SlsSpace.lg),
          Text(l.ocrLabelSize, style: t.titleSmall),
          const SizedBox(height: SlsSpace.xs),
          Wrap(
            spacing: SlsSpace.sm,
            runSpacing: SlsSpace.xs,
            children: [
              for (final s in ocrSizes)
                ChoiceChip(
                  key: Key('ocr-size-${s.$1}x${s.$2}'),
                  label: Text('\u2066${s.$1}×${s.$2} mm\u2069'),
                  selected: s == _size,
                  onSelected: (_) {
                    setState(() => _size = s);
                    _map();
                  },
                ),
            ],
          ),
          const SizedBox(height: SlsSpace.lg),
          Row(
            children: [
              Expanded(
                child: FilledButton.icon(
                  key: const Key('ocr-camera'),
                  onPressed: _busy ? null : () => _take(true),
                  icon: const Icon(Icons.photo_camera_rounded),
                  label: Text(l.ocrTakePhoto),
                ),
              ),
              const SizedBox(width: SlsSpace.sm),
              Expanded(
                child: OutlinedButton.icon(
                  key: const Key('ocr-gallery'),
                  onPressed: _busy ? null : () => _take(false),
                  icon: const Icon(Icons.photo_library_rounded),
                  label: Text(l.ocrPickPhoto),
                ),
              ),
            ],
          ),
          const SizedBox(height: SlsSpace.md),
          if (_busy) const LinearProgressIndicator(),
          if (_error != null) Text(_error!, style: TextStyle(color: c.error)),
          if (r != null && r.isEmpty)
            Text(l.ocrNothing, key: const Key('ocr-nothing'), style: t.bodyMedium),
          if (r != null && !r.isEmpty) ...[
            Text(
              l.ocrFound('${r.texts}', '${r.codes}'),
              key: const Key('ocr-found'),
              style: t.titleSmall,
            ),
            if (r.lowConfidence.isNotEmpty)
              Text(
                l.ocrLowCount('${r.lowConfidence.length}'),
                key: const Key('ocr-low-count'),
                style: t.bodyMedium?.copyWith(color: c.error),
              ),
            const SizedBox(height: SlsSpace.sm),
            AspectRatio(
              aspectRatio: r.document.canvas.width / r.document.canvas.height,
              child: LabelPreview(key: const Key('ocr-preview'), document: r.document),
            ),
            const SizedBox(height: SlsSpace.sm),
            for (final e in r.document.elements) _row(e, low: r.lowConfidence.contains(e.id)),
            const SizedBox(height: SlsSpace.md),
            FilledButton.icon(
              key: const Key('ocr-open'),
              onPressed: _open,
              icon: const Icon(Icons.edit_rounded),
              label: Text(l.ocrOpenEditor),
            ),
            const SizedBox(height: SlsSpace.xs),
            Text(l.ocrReviewNote, style: t.bodySmall),
          ],
        ],
      ),
    );
  }

  Widget _row(LabelElement e, {bool low = false}) => ListTile(
    key: low ? Key('ocr-low-${e.id}') : null,
    dense: true,
    contentPadding: EdgeInsets.zero,
    leading: Icon(
      low
          ? Icons.warning_amber_rounded
          : switch (e) {
              BarcodeElement() => Icons.view_week_rounded,
              QrElement() => Icons.qr_code_2_rounded,
              _ => Icons.text_fields_rounded,
            },
      color: low ? Theme.of(context).colorScheme.error : null,
    ),
    title: Text(
      switch (e) {
        TextElement(:final text) => text,
        BarcodeElement(:final data) => data,
        QrElement(:final data) => data,
        _ => '',
      },
      maxLines: 2,
      overflow: TextOverflow.ellipsis,
      textDirection: _hasArabic(e) ? TextDirection.rtl : TextDirection.ltr,
    ),
    subtitle: Text(
      low ? '${e.name ?? ''} · ${AppLocalizations.of(context).ocrLowConfidence}' : (e.name ?? ''),
    ),
  );
}

bool _hasArabic(LabelElement e) => e is TextElement && RegExp('[\u0600-\u06FF]').hasMatch(e.text);
