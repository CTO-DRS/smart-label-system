import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:sls_lan/sls_lan.dart';

import '../../../designsystem/tokens.dart';
import '../../../shared/l10n/gen/app_localizations.dart';

/// Scan the host's QR code, or type its address, port and PIN.
class LanConnectForm extends StatefulWidget {
  const LanConnectForm({
    super.key,
    required this.busy,
    required this.canScan,
    required this.onScan,
    required this.onConnect,
  });
  final bool busy, canScan;
  final VoidCallback onScan;
  final ValueChanged<PairingPayload> onConnect;

  @override
  State<LanConnectForm> createState() => _LanConnectFormState();
}

class _LanConnectFormState extends State<LanConnectForm> {
  final _ip = TextEditingController();
  final _port = TextEditingController(text: '$lanDefaultPort');
  final _pin = TextEditingController();
  String? _invalid;

  @override
  void dispose() {
    _ip.dispose();
    _port.dispose();
    _pin.dispose();
    super.dispose();
  }

  void _submit() {
    final p = PairingPayload.tryParse(
      '${_ip.text.trim()}:${_port.text.trim()}:${_pin.text.trim()}',
    );
    setState(() => _invalid = p == null ? AppLocalizations.of(context).lanBadAddress : null);
    if (p != null) widget.onConnect(p);
  }

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    final t = Theme.of(context).textTheme;
    const ltr = TextDirection.ltr;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Text(l.lanConnectTitle, style: t.titleMedium),
        const SizedBox(height: SlsSpace.xs),
        Text(l.lanConnectHint, style: t.bodySmall),
        const SizedBox(height: SlsSpace.lg),
        if (widget.canScan) ...[
          FilledButton.icon(
            key: const Key('lan-scan'),
            onPressed: widget.busy ? null : widget.onScan,
            icon: const Icon(Icons.qr_code_scanner_rounded),
            label: Text(l.lanScanQr),
          ),
          const SizedBox(height: SlsSpace.lg),
        ],
        Row(
          children: [
            Expanded(
              flex: 3,
              child: TextField(
                key: const Key('lan-ip'),
                controller: _ip,
                textDirection: ltr,
                keyboardType: const TextInputType.numberWithOptions(decimal: true),
                decoration: InputDecoration(labelText: l.lanHostAddress, hintText: '192.168.1.20'),
              ),
            ),
            const SizedBox(width: SlsSpace.sm),
            Expanded(
              flex: 2,
              child: TextField(
                key: const Key('lan-port'),
                controller: _port,
                textDirection: ltr,
                keyboardType: TextInputType.number,
                inputFormatters: [FilteringTextInputFormatter.digitsOnly],
                decoration: InputDecoration(labelText: l.lanPort),
              ),
            ),
          ],
        ),
        const SizedBox(height: SlsSpace.sm),
        TextField(
          key: const Key('lan-pin'),
          controller: _pin,
          textDirection: ltr,
          keyboardType: TextInputType.number,
          maxLength: 6,
          inputFormatters: [FilteringTextInputFormatter.digitsOnly],
          decoration: InputDecoration(labelText: l.lanPin, errorText: _invalid),
          onSubmitted: (_) => _submit(),
        ),
        const SizedBox(height: SlsSpace.sm),
        OutlinedButton.icon(
          key: const Key('lan-connect'),
          onPressed: widget.busy ? null : _submit,
          icon: const Icon(Icons.link_rounded),
          label: Text(l.lanConnect),
        ),
      ],
    );
  }
}
