import 'package:flutter/material.dart';
import 'package:mobile_scanner/mobile_scanner.dart';

import '../../designsystem/tokens.dart';
import '../../shared/l10n/gen/app_localizations.dart';

/// Full-screen camera scanner. Pops with the first code read, or with the
/// number typed in «أدخل الرقم يدوياً». [preview] replaces the camera (tests
/// and screenshots have no camera).
class ScanPage extends StatefulWidget {
  const ScanPage({super.key, this.preview});
  final Widget? preview;

  @override
  State<ScanPage> createState() => _ScanPageState();
}

class _ScanPageState extends State<ScanPage> {
  MobileScannerController? _cam;
  bool _done = false;

  static const _formats = [
    BarcodeFormat.ean13,
    BarcodeFormat.ean8,
    BarcodeFormat.upcA,
    BarcodeFormat.upcE,
    BarcodeFormat.code128,
    BarcodeFormat.code39,
    BarcodeFormat.qrCode,
  ];

  @override
  void initState() {
    super.initState();
    if (widget.preview == null) {
      _cam = MobileScannerController(
        formats: _formats,
        detectionSpeed: DetectionSpeed.noDuplicates,
      );
    }
  }

  @override
  void dispose() {
    _cam?.dispose();
    super.dispose();
  }

  void _finish(String? code) {
    if (_done || !mounted) return;
    _done = true;
    Navigator.of(context).pop(code);
  }

  Future<void> _manual() async {
    final code = await showManualCodeDialog(context);
    if (code != null) _finish(code);
  }

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    final t = Theme.of(context).textTheme;
    final cam = _cam;
    final camera =
        widget.preview ??
        MobileScanner(
          controller: cam,
          onDetect: (c) {
            final v = c.barcodes.map((b) => b.rawValue).whereType<String>().firstOrNull;
            if (v != null && v.trim().isNotEmpty) _finish(v.trim());
          },
          errorBuilder: (ctx, e) => Center(
            child: Padding(
              padding: const EdgeInsets.all(SlsSpace.xl),
              child: Text(
                l.scanNoCamera,
                textAlign: TextAlign.center,
                style: t.bodyLarge?.copyWith(color: Colors.white),
              ),
            ),
          ),
        );
    return Scaffold(
      backgroundColor: Colors.black,
      appBar: AppBar(
        backgroundColor: Colors.black,
        foregroundColor: Colors.white,
        titleTextStyle: t.titleLarge?.copyWith(color: Colors.white),
        title: Text(l.camScanTitle),
        actions: [
          if (cam != null)
            IconButton(
              tooltip: l.scanTorch,
              icon: const Icon(Icons.flashlight_on_rounded),
              onPressed: cam.toggleTorch,
            ),
        ],
      ),
      body: Stack(
        fit: StackFit.expand,
        children: [
          camera,
          const IgnorePointer(child: _Frame()),
          Positioned(
            left: SlsSpace.xl,
            right: SlsSpace.xl,
            bottom: SlsSpace.xxl,
            child: SafeArea(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Text(
                    l.camScanHint,
                    textAlign: TextAlign.center,
                    style: t.bodyLarge?.copyWith(color: Colors.white),
                  ),
                  const SizedBox(height: SlsSpace.lg),
                  FilledButton.tonalIcon(
                    key: const Key('scan-manual'),
                    onPressed: _manual,
                    icon: const Icon(Icons.keyboard_rounded),
                    label: Text(l.scanManual),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _Frame extends StatelessWidget {
  const _Frame();
  @override
  Widget build(BuildContext context) => Center(
    child: AspectRatio(
      aspectRatio: 1.6,
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 36),
        child: DecoratedBox(
          decoration: BoxDecoration(
            border: Border.all(color: Theme.of(context).colorScheme.primary, width: 3),
            borderRadius: BorderRadius.circular(SlsRadius.lg),
          ),
        ),
      ),
    ),
  );
}

/// Typed bar code (Windows, no camera, or the user prefers typing).
Future<String?> showManualCodeDialog(BuildContext context) {
  final l = AppLocalizations.of(context);
  final c = TextEditingController();
  return showDialog<String>(
    context: context,
    builder: (ctx) => AlertDialog(
      title: Text(l.scanManual),
      content: TextField(
        key: const Key('manual-code'),
        controller: c,
        autofocus: true,
        keyboardType: TextInputType.number,
        decoration: InputDecoration(hintText: l.barcodeValue),
        onSubmitted: (v) => Navigator.pop(ctx, v.trim().isEmpty ? null : v.trim()),
      ),
      actions: [
        TextButton(onPressed: () => Navigator.pop(ctx), child: Text(l.cancel)),
        FilledButton(
          onPressed: () => Navigator.pop(ctx, c.text.trim().isEmpty ? null : c.text.trim()),
          child: Text(l.ok),
        ),
      ],
    ),
  );
}
