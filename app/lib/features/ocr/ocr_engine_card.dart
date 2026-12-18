import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:sls_assistant/sls_assistant.dart';

import '../../designsystem/tokens.dart';
import '../../shared/l10n/gen/app_localizations.dart';
import 'ocr_engine.dart';

/// Size as `5.3 MB`, kept left-to-right inside Arabic text.
String mbText(int bytes) => '\u2066${(bytes / 1000000).toStringAsFixed(1)} MB\u2069';

/// Engine picker («تلقائي / لاتيني سريع / عربي + إنجليزي») and the Arabic
/// pack: download on request with its size, progress, cancel and remove.
/// Shown only where Tesseract is supported (Android).
class OcrEngineCard extends ConsumerStatefulWidget {
  const OcrEngineCard({super.key});

  @override
  ConsumerState<OcrEngineCard> createState() => _OcrEngineCardState();
}

class _OcrEngineCardState extends ConsumerState<OcrEngineCard> {
  (int, int)? _progress;
  OcrCancel? _cancel;
  String? _error;

  Future<void> _download() async {
    final l = AppLocalizations.of(context);
    final m = await ref.read(ocrPackManagerProvider.future);
    final cancel = _cancel = OcrCancel();
    setState(() {
      _error = null;
      _progress = (0, m.pack.totalBytes);
    });
    try {
      await m.install(
        cancel: cancel,
        onProgress: (d, t) {
          if (mounted) setState(() => _progress = (d, t));
        },
      );
    } on OcrPackException catch (e) {
      if (e.code != 'cancelled' && mounted) {
        setState(() => _error = e.code == 'checksum' ? l.ocrPackChecksum : l.ocrPackFailed(e.code));
      }
    } on Object catch (e) {
      if (mounted) setState(() => _error = l.ocrPackFailed('$e'));
    } finally {
      _cancel = null;
      if (mounted) setState(() => _progress = null);
      ref.invalidate(ocrPackStateProvider);
    }
  }

  Future<void> _remove() async {
    await (await ref.read(ocrPackManagerProvider.future)).remove();
    ref.invalidate(ocrPackStateProvider);
  }

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    final t = Theme.of(context).textTheme;
    final c = Theme.of(context).colorScheme;
    final installed = ref.watch(ocrPackStateProvider).value == OcrPackState.installed;
    final choice = ref.watch(ocrEngineChoiceProvider).value ?? OcrEngineChoice.auto;
    final pack = ref.watch(ocrPackManagerProvider).value?.pack ?? arabicOcrPack;
    final size = mbText(pack.totalBytes);
    final p = _progress;
    return Card(
      key: const Key('ocr-engine-card'),
      margin: EdgeInsets.zero,
      child: Padding(
        padding: const EdgeInsets.all(SlsSpace.md),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Text(l.ocrEngineTitle, style: t.titleSmall),
            const SizedBox(height: SlsSpace.xs),
            SegmentedButton<OcrEngineChoice>(
              key: const Key('ocr-engine'),
              showSelectedIcon: false,
              segments: [
                ButtonSegment(value: OcrEngineChoice.auto, label: Text(l.ocrEngineAuto)),
                ButtonSegment(value: OcrEngineChoice.mlkit, label: Text(l.ocrEngineLatin)),
                ButtonSegment(
                  value: OcrEngineChoice.tesseract,
                  label: Text(l.ocrEngineArabic),
                  enabled: installed,
                ),
              ],
              selected: {choice},
              onSelectionChanged: (s) => saveOcrEngineChoice(ref, s.first),
            ),
            const Divider(height: SlsSpace.xl),
            Row(
              children: [
                Icon(
                  installed ? Icons.check_circle_rounded : Icons.download_for_offline_outlined,
                  color: installed ? c.primary : c.onSurfaceVariant,
                ),
                const SizedBox(width: SlsSpace.sm),
                Expanded(child: Text(l.ocrArabicPack, style: t.titleSmall)),
              ],
            ),
            const SizedBox(height: SlsSpace.xs),
            Text(
              installed ? l.ocrPackInstalled(size) : l.ocrPackNotInstalled(size),
              key: const Key('ocr-pack-status'),
              style: t.bodySmall,
            ),
            if (p != null) ...[
              const SizedBox(height: SlsSpace.sm),
              LinearProgressIndicator(value: p.$2 == 0 ? null : p.$1 / p.$2),
              const SizedBox(height: SlsSpace.xs),
              Text(l.ocrPackDownloading(mbText(p.$1), mbText(p.$2)), style: t.bodySmall),
            ],
            if (_error != null)
              Padding(
                padding: const EdgeInsets.only(top: SlsSpace.xs),
                child: Text(
                  _error!,
                  key: const Key('ocr-pack-error'),
                  style: TextStyle(color: c.error),
                ),
              ),
            const SizedBox(height: SlsSpace.sm),
            Align(
              alignment: AlignmentDirectional.centerStart,
              child: p != null
                  ? TextButton(
                      key: const Key('ocr-pack-cancel'),
                      onPressed: () => _cancel?.cancelled = true,
                      child: Text(l.ocrPackCancel),
                    )
                  : installed
                  ? TextButton.icon(
                      key: const Key('ocr-pack-remove'),
                      onPressed: _remove,
                      icon: const Icon(Icons.delete_outline_rounded),
                      label: Text(l.ocrPackRemove),
                    )
                  : FilledButton.tonalIcon(
                      key: const Key('ocr-pack-download'),
                      onPressed: _download,
                      icon: const Icon(Icons.download_rounded),
                      label: Text(l.ocrPackDownload(size)),
                    ),
            ),
          ],
        ),
      ),
    );
  }
}
