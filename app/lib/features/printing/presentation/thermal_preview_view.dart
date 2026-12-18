import 'package:flutter/material.dart';
import 'package:sls_core/sls_core.dart';
import 'package:sls_printing/sls_printing.dart';

import '../../../designsystem/tokens.dart';
import '../../../shared/l10n/gen/app_localizations.dart';
import '../application/print_service.dart';

/// The thermal preview of a prepared job, built from its own plan (no
/// second renderer): bitmap dots, native command dots and printer-font text
/// cells, and what the head will not print.
ThermalPreview thermalPreviewOf(PreparedJob job) => buildThermalPreview(
  job.plan,
  headDots: job.setup.info.maxWidthDots,
  doc: job.document,
  offsetXDots: job.setup.profile.offsetXDots,
  offsetYDots: job.setup.profile.offsetYDots,
  reference: job.preview,
);

const _bitmapColor = Color(0xFF1B1B1F);
const _nativeColor = Color(0xFF1565C0);
const _textColor = Color(0xFF00897B);
const _clipColor = Color(0xFFD32F2F);

/// «معاينة حرارية»: zoomable dot grid, legend and clipping warnings.
class ThermalPreviewSection extends StatefulWidget {
  const ThermalPreviewSection({super.key, required this.job});
  final PreparedJob job;

  @override
  State<ThermalPreviewSection> createState() => _ThermalPreviewSectionState();
}

class _ThermalPreviewSectionState extends State<ThermalPreviewSection> {
  late ThermalPreview _p = thermalPreviewOf(widget.job);
  final _zoom = TransformationController();

  @override
  void didUpdateWidget(ThermalPreviewSection old) {
    super.didUpdateWidget(old);
    if (!identical(old.job, widget.job)) _p = thermalPreviewOf(widget.job);
  }

  @override
  void dispose() {
    _zoom.dispose();
    super.dispose();
  }

  String _name(String id) {
    final e = widget.job.document.elementById(id);
    if (e == null) return id;
    return e.name ?? (e is TextElement ? e.text : e.kind.name);
  }

  String _clipText(AppLocalizations l, ClippedPart c) {
    final n = '\u2068${_name(c.elementId)}\u2069';
    if (c.pastHead) return l.thermalClippedHead(n, '${c.dots}');
    final edge = switch (c.edge) {
      ClipEdge.left => l.edgeLeft,
      ClipEdge.right => l.edgeRight,
      ClipEdge.top => l.edgeTop,
      ClipEdge.bottom => l.edgeBottom,
    };
    return l.thermalClipped(n, '${c.dots}', edge);
  }

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    final t = Theme.of(context).textTheme;
    final p = _p;
    return Column(
      key: const Key('thermal-preview'),
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 640, maxHeight: 520),
            child: AspectRatio(
              aspectRatio: p.width / p.height,
              child: ClipRect(
                child: InteractiveViewer(
                  key: const Key('thermal-zoom'),
                  transformationController: _zoom,
                  maxScale: 40,
                  child: Directionality(
                    textDirection: TextDirection.ltr,
                    child: CustomPaint(size: Size.infinite, painter: ThermalDotsPainter(p, _zoom)),
                  ),
                ),
              ),
            ),
          ),
        ),
        const SizedBox(height: SlsSpace.sm),
        Text(
          '${l.thermalSize('\u2066${p.width} × ${p.height}\u2069', '${p.dpi}')} · ${l.thermalPreviewHint}',
          style: t.bodySmall,
        ),
        const SizedBox(height: SlsSpace.xs),
        Wrap(
          spacing: SlsSpace.md,
          runSpacing: SlsSpace.xs,
          children: [
            _legend(_bitmapColor, l.thermalLegendBitmap, t),
            _legend(_nativeColor, l.thermalLegendNative, t),
            _legend(_textColor, l.thermalLegendText, t),
          ],
        ),
        const SizedBox(height: SlsSpace.xs),
        if (p.clipped.isEmpty)
          Text(l.thermalNoClip, key: const Key('thermal-no-clip'), style: t.bodySmall)
        else
          for (final c in p.clipped)
            Row(
              key: Key('thermal-clip-${c.elementId}-${c.edge.name}'),
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Icon(Icons.content_cut_rounded, size: 18, color: _clipColor),
                const SizedBox(width: SlsSpace.xs),
                Expanded(
                  child: Text(_clipText(l, c), style: t.bodySmall?.copyWith(color: _clipColor)),
                ),
              ],
            ),
      ],
    );
  }

  Widget _legend(Color c, String label, TextTheme t) => Row(
    mainAxisSize: MainAxisSize.min,
    children: [
      Container(width: 12, height: 12, color: c),
      const SizedBox(width: SlsSpace.xs),
      Text(label, style: t.bodySmall),
    ],
  );
}

/// Paints one rectangle per run of equal dots, a red bar on each edge that
/// loses content, and the dot grid once a dot is at least 6 px on screen.
class ThermalDotsPainter extends CustomPainter {
  ThermalDotsPainter(this.p, this.zoom) : super(repaint: zoom);
  final ThermalPreview p;
  final TransformationController zoom;

  @override
  void paint(Canvas canvas, Size size) {
    final s = size.width / p.width;
    canvas.drawRect(Offset.zero & size, Paint()..color = Colors.white);
    final paints = {
      DotKind.bitmap: Paint()..color = _bitmapColor,
      DotKind.native: Paint()..color = _nativeColor,
      DotKind.nativeText: Paint()..color = _textColor,
    };
    for (var y = 0; y < p.height; y++) {
      for (final (x, n, k) in p.runs(y)) {
        canvas.drawRect(Rect.fromLTWH(x * s, y * s, n * s, s), paints[k]!);
      }
    }
    final scale = zoom.value.getMaxScaleOnAxis();
    if (s * scale >= 6) {
      final grid = Paint()
        ..color = const Color(0x33000000)
        ..strokeWidth = 1 / scale;
      for (var x = 0; x <= p.width; x++) {
        canvas.drawLine(Offset(x * s, 0), Offset(x * s, size.height), grid);
      }
      for (var y = 0; y <= p.height; y++) {
        canvas.drawLine(Offset(0, y * s), Offset(size.width, y * s), grid);
      }
    }
    final clip = Paint()..color = _clipColor;
    final bar = 4 / scale;
    for (final e in {for (final c in p.clipped) c.edge}) {
      canvas.drawRect(switch (e) {
        ClipEdge.left => Rect.fromLTWH(0, 0, bar, size.height),
        ClipEdge.right => Rect.fromLTWH(size.width - bar, 0, bar, size.height),
        ClipEdge.top => Rect.fromLTWH(0, 0, size.width, bar),
        ClipEdge.bottom => Rect.fromLTWH(0, size.height - bar, size.width, bar),
      }, clip);
    }
  }

  @override
  bool shouldRepaint(ThermalDotsPainter old) => !identical(old.p, p);
}
