import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart' as intl;
import 'package:qr/qr.dart';

import '../../../designsystem/tokens.dart';
import '../../../shared/l10n/gen/app_localizations.dart';
import '../application/lan_providers.dart';
import 'lan_errors.dart';
import 'lan_trusted_devices.dart';

/// Settings → «مضيف طباعة» (Windows): off by default. When on, shows the
/// PIN, the address and a QR code (`ip:port:pin`) for phones, and the log
/// of print requests; «الأجهزة الموثوقة» lists the trusted phones.
class LanHostSection extends ConsumerStatefulWidget {
  const LanHostSection({super.key});

  @override
  ConsumerState<LanHostSection> createState() => _LanHostSectionState();
}

class _LanHostSectionState extends ConsumerState<LanHostSection> {
  final _port = TextEditingController();

  @override
  void dispose() {
    _port.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    final t = Theme.of(context).textTheme;
    final s = ref.watch(lanHostControllerProvider);
    final ctrl = ref.read(lanHostControllerProvider.notifier);
    if (_port.text.isEmpty && s.loaded) _port.text = '${s.port}';
    final payload = s.payload;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        SwitchListTile(
          key: const Key('lan-host-switch'),
          contentPadding: EdgeInsets.zero,
          value: s.enabled,
          title: Text(l.lanHostSwitch),
          subtitle: Text(l.lanHostOffNote),
          onChanged: s.loaded ? ctrl.setEnabled : null,
        ),
        Row(
          children: [
            SizedBox(
              width: 120,
              child: TextField(
                key: const Key('lan-host-port'),
                controller: _port,
                textDirection: TextDirection.ltr,
                keyboardType: TextInputType.number,
                inputFormatters: [FilteringTextInputFormatter.digitsOnly],
                decoration: InputDecoration(labelText: l.lanPort, isDense: true),
              ),
            ),
            const SizedBox(width: SlsSpace.sm),
            TextButton(
              onPressed: () => ctrl.setPort(int.tryParse(_port.text) ?? s.port),
              child: Text(l.lanApply),
            ),
          ],
        ),
        const SizedBox(height: SlsSpace.sm),
        _note(context, Icons.shield_outlined, l.lanFirewallNote),
        _note(context, Icons.lock_outline_rounded, l.lanSecurityNote),
        const SizedBox(height: SlsSpace.sm),
        if (s.loaded) const LanTrustedDevices(),
        if (s.error != null)
          Text(
            l.lanHostError(s.error!),
            key: const Key('lan-host-error'),
            style: TextStyle(color: Theme.of(context).colorScheme.error),
          ),
        if (s.running && payload == null) Text(l.lanNoNetwork, key: const Key('lan-no-network')),
        if (payload != null) ...[
          const SizedBox(height: SlsSpace.md),
          Wrap(
            spacing: SlsSpace.xl,
            runSpacing: SlsSpace.md,
            crossAxisAlignment: WrapCrossAlignment.center,
            children: [
              Container(
                key: const Key('lan-host-qr'),
                color: Colors.white,
                padding: const EdgeInsets.all(10),
                child: CustomPaint(size: const Size.square(160), painter: QrPainter(payload)),
              ),
              Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisSize: MainAxisSize.min,
                children: [
                  Text(l.lanHostPin, style: t.labelMedium),
                  SelectableText(
                    s.pin,
                    key: const Key('lan-host-pin'),
                    textDirection: TextDirection.ltr,
                    style: t.headlineMedium?.copyWith(letterSpacing: 6),
                  ),
                  const SizedBox(height: SlsSpace.xs),
                  Text(l.lanHostAddress, style: t.labelMedium),
                  SelectableText(
                    '${s.addresses.first}:${s.port}',
                    textDirection: TextDirection.ltr,
                    style: t.titleMedium,
                  ),
                  const SizedBox(height: SlsSpace.xs),
                  Text(l.lanPaired('${s.paired}'), style: t.bodySmall),
                  TextButton.icon(
                    key: const Key('lan-new-pin'),
                    onPressed: ctrl.newPin,
                    icon: const Icon(Icons.refresh_rounded),
                    label: Text(l.lanNewPin),
                  ),
                ],
              ),
            ],
          ),
          const SizedBox(height: SlsSpace.sm),
          _note(context, Icons.smartphone_rounded, l.lanScanFromPhone),
          const SizedBox(height: SlsSpace.md),
          Text(l.lanJobLog, style: t.titleSmall),
          if (s.log.isEmpty) Text(l.lanNoJobs, style: t.bodySmall),
          for (final r in s.log.take(10))
            ListTile(
              dense: true,
              contentPadding: EdgeInsets.zero,
              leading: Icon(
                r.ok ? Icons.check_circle_outline_rounded : Icons.error_outline_rounded,
                color: r.ok ? Colors.green.shade700 : Theme.of(context).colorScheme.error,
              ),
              title: Text(
                '${r.name.isEmpty ? '—' : isolateSizes(r.name)} · ${r.printerName} × ${r.copies}',
              ),
              subtitle: Text(
                '${r.device} · ${intl.DateFormat.Hm().format(r.at)}${r.ok ? '' : ' · ${r.error}'}',
                maxLines: 2,
                overflow: TextOverflow.ellipsis,
              ),
            ),
        ],
      ],
    );
  }

  Widget _note(BuildContext context, IconData icon, String text) => Row(
    crossAxisAlignment: CrossAxisAlignment.start,
    children: [
      Icon(icon, size: 18, color: Theme.of(context).hintColor),
      const SizedBox(width: SlsSpace.sm),
      Expanded(child: Text(text, style: Theme.of(context).textTheme.bodySmall)),
    ],
  );
}

/// Draws [data] as a QR code (medium error correction), black on white.
class QrPainter extends CustomPainter {
  QrPainter(this.data)
    : _image = QrImage(QrCode.fromData(data: data, errorCorrectLevel: QrErrorCorrectLevel.M));
  final String data;
  final QrImage _image;

  @override
  void paint(Canvas canvas, Size size) {
    final n = _image.moduleCount;
    final m = size.width / n;
    final p = Paint()..color = Colors.black;
    for (var y = 0; y < n; y++) {
      for (var x = 0; x < n; x++) {
        if (_image.isDark(y, x)) canvas.drawRect(Rect.fromLTWH(x * m, y * m, m + 0.3, m + 0.3), p);
      }
    }
  }

  @override
  bool shouldRepaint(QrPainter old) => old.data != data;
}
