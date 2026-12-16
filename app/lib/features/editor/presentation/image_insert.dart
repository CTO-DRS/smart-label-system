import 'dart:typed_data';
import 'dart:ui' as ui;

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:sls_core/sls_core.dart';
import 'package:sls_printing/sls_printing.dart';

import '../../../designsystem/tokens.dart';
import '../../../shared/files/file_access.dart';
import '../../../shared/l10n/gen/app_localizations.dart';
import '../../printing/presentation/bitmap_view.dart';
import '../application/editor_controller.dart';

/// Pick a PNG/JPG → preview it as the printer will print it (1-bit,
/// Floyd–Steinberg at 203 dpi, at the size it will get on the label) →
/// insert it as an image element.
Future<void> insertImageFlow(BuildContext context, WidgetRef ref, String designId) async {
  final l = AppLocalizations.of(context);
  final messenger = ScaffoldMessenger.of(context);
  void toast(String m) => messenger.showSnackBar(SnackBar(content: Text(m)));
  final ctrl = ref.read(editorControllerProvider(designId).notifier);
  final doc = ref.read(editorControllerProvider(designId)).document;
  if (doc == null) return;
  PickedFile? f;
  try {
    f = await ref
        .read(fileAccessProvider)
        .open(label: l.imageFiles, extensions: const ['png', 'jpg', 'jpeg']);
  } on PickerUnavailable {
    toast(l.imageUnsupported);
    return;
  } on Object catch (e) {
    toast(l.operationFailed('$e'));
    return;
  }
  if (f == null) return;
  if (f.bytes.length > SlabelPackage.maxAssetBytes) return toast(l.imageTooLarge);
  final header = sniffImage(f.bytes);
  if (header == null) return toast(l.imageUnsupported);
  final frame = imageFrameFor(header.width, header.height, doc.canvas);
  if (!context.mounted) return;
  final ok = await showDialog<bool>(
    context: context,
    builder: (_) => ImageInsertDialog(bytes: f!.bytes, frame: frame),
  );
  if (ok != true) return;
  try {
    await ctrl.addImage(LabelAsset(bytes: f.bytes, mime: header.mime), header.width, header.height);
  } on Object catch (e) {
    toast(l.operationFailed('$e'));
  }
}

/// Decodes [bytes] at [dotsW]×[dotsH] and dithers it to 1 bit exactly like
/// the print rasterizer does for photos.
Future<MonoBitmap> ditherPreview(Uint8List bytes, int dotsW, int dotsH) async {
  final codec = await ui.instantiateImageCodec(bytes, targetWidth: dotsW, targetHeight: dotsH);
  final img = (await codec.getNextFrame()).image;
  final data = await img.toByteData(format: ui.ImageByteFormat.rawRgba);
  final w = img.width, h = img.height;
  img.dispose();
  codec.dispose();
  return floydSteinberg(GrayImage.fromRgba(w, h, data!.buffer.asUint8List()));
}

class ImageInsertDialog extends StatefulWidget {
  const ImageInsertDialog({super.key, required this.bytes, required this.frame, this.dpi = 203});
  final Uint8List bytes;
  final Frame frame;
  final int dpi;

  @override
  State<ImageInsertDialog> createState() => _ImageInsertDialogState();
}

class _ImageInsertDialogState extends State<ImageInsertDialog> {
  late final Future<MonoBitmap> _preview = ditherPreview(
    widget.bytes,
    Hmm(widget.frame.width).toDots(widget.dpi).clamp(1, 4000),
    Hmm(widget.frame.height).toDots(widget.dpi).clamp(1, 8000),
  );

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    final mm =
        '${(widget.frame.width / 100).toStringAsFixed(1)} × '
        '${(widget.frame.height / 100).toStringAsFixed(1)} mm';
    Widget pane(String title, Widget child) => Expanded(
      child: Column(
        children: [
          Text(title, style: Theme.of(context).textTheme.labelLarge),
          const SizedBox(height: SlsSpace.sm),
          AspectRatio(
            aspectRatio: widget.frame.width / widget.frame.height,
            child: DecoratedBox(
              decoration: BoxDecoration(
                color: Colors.white,
                border: Border.all(color: Colors.black12),
              ),
              child: child,
            ),
          ),
        ],
      ),
    );
    return AlertDialog(
      key: const Key('image-insert-dialog'),
      title: Text(l.addImage),
      content: SizedBox(
        width: 520,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                pane(l.imageOriginal, Image.memory(widget.bytes, fit: BoxFit.contain)),
                const SizedBox(width: SlsSpace.md),
                pane(
                  l.imagePrinted,
                  FutureBuilder<MonoBitmap>(
                    future: _preview,
                    builder: (_, s) => s.hasData
                        ? BitmapView(key: const Key('image-dither-preview'), bitmap: s.data!)
                        : s.hasError
                        ? Center(child: Text(l.imageUnsupported, textAlign: TextAlign.center))
                        : const Center(child: CircularProgressIndicator()),
                  ),
                ),
              ],
            ),
            const SizedBox(height: SlsSpace.sm),
            Text(mm, textDirection: TextDirection.ltr),
          ],
        ),
      ),
      actions: [
        TextButton(onPressed: () => Navigator.pop(context, false), child: Text(l.cancel)),
        FilledButton(
          key: const Key('image-insert-confirm'),
          onPressed: () => Navigator.pop(context, true),
          child: Text(l.insert),
        ),
      ],
    );
  }
}
