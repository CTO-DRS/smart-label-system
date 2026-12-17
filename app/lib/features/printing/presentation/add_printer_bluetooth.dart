import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../designsystem/surfaces.dart';
import '../../../designsystem/tokens.dart';
import '../../../shared/l10n/gen/app_localizations.dart';
import '../application/bluetooth_discovery.dart';
import '../application/printer_discovery.dart';
import 'found_printer_card.dart';

/// Add printer: the Bluetooth Classic (SPP) source on Android. Lists paired
/// devices with a low-confidence suggestion from the device name, and can
/// search nearby devices. Hidden where Bluetooth printing does not exist.
class AddPrinterBluetoothSection extends ConsumerStatefulWidget {
  const AddPrinterBluetoothSection({super.key, required this.onPick});

  final Future<void> Function(DiscoveredPrinter) onPick;

  @override
  ConsumerState<AddPrinterBluetoothSection> createState() => _State();
}

class _State extends ConsumerState<AddPrinterBluetoothSection> {
  bool _searching = false;
  BluetoothScan? _nearby;

  Future<void> _search() async {
    setState(() => _searching = true);
    final scan = await ref.read(bluetoothScannerProvider).discover();
    if (mounted) {
      setState(() {
        _searching = false;
        _nearby = scan;
      });
    }
  }

  String _problem(AppLocalizations l, BluetoothScan s) => switch (s.problem!) {
    BluetoothProblem.unsupported => l.btProblemUnsupported,
    BluetoothProblem.off => l.btProblemOff,
    BluetoothProblem.denied => l.btProblemDenied,
    BluetoothProblem.failed => l.btProblemFailed(s.detail ?? ''),
  };

  @override
  Widget build(BuildContext context) {
    if (!ref.watch(bluetoothScannerProvider).available) return const SizedBox.shrink();
    final l = AppLocalizations.of(context);
    final t = Theme.of(context).textTheme;
    final paired = ref.watch(pairedBluetoothProvider);
    final table = ref.watch(detectionTableProvider).value;
    final pairedScan = paired.value?.$1;
    final shown = <String?>{for (final p in pairedScan?.printers ?? const []) p.address};
    final nearby = [
      if (_nearby != null && table != null)
        for (final f in _nearby!.printers)
          if (!shown.contains(f.address)) suggest(f, table),
    ];
    final skipped = (pairedScan?.bleOnlySkipped ?? 0) + (_nearby?.bleOnlySkipped ?? 0);
    return Padding(
      padding: const EdgeInsets.only(top: SlsSpace.lg),
      child: SlsCard(
        key: const Key('bt-section'),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                const Icon(Icons.bluetooth_rounded),
                const SizedBox(width: SlsSpace.sm),
                Expanded(child: Text(l.btSectionTitle, style: t.titleSmall)),
              ],
            ),
            const SizedBox(height: SlsSpace.xs),
            Text(l.btSectionHint, style: t.bodySmall),
            const SizedBox(height: SlsSpace.md),
            ...paired.when(
              loading: () => [const LinearProgressIndicator()],
              error: (e, _) => [Text(l.btProblemFailed('$e'))],
              data: (r) => [
                if (r.$1.problem != null)
                  Text(_problem(l, r.$1), key: const Key('bt-problem'), style: t.bodyMedium)
                else if (r.$2.isEmpty)
                  Text(l.btNonePaired, style: t.bodyMedium),
                for (final d in r.$2) ...[
                  FoundPrinterCard(d, onTap: () => widget.onPick(d)),
                  const SizedBox(height: SlsSpace.sm),
                ],
              ],
            ),
            if (nearby.isNotEmpty) ...[
              const SizedBox(height: SlsSpace.sm),
              Text(l.btNearbyTitle, style: t.labelLarge),
              const SizedBox(height: SlsSpace.xs),
              for (final d in nearby) ...[
                FoundPrinterCard(d, onTap: () => widget.onPick(d)),
                const SizedBox(height: SlsSpace.sm),
              ],
            ] else if (_nearby != null && _nearby!.problem != null)
              Text(_problem(l, _nearby!), style: t.bodyMedium)
            else if (_nearby != null)
              Text(l.btNoneNearby, style: t.bodyMedium),
            if (skipped > 0) ...[
              const SizedBox(height: SlsSpace.xs),
              Text(l.btBleSkipped(skipped), key: const Key('bt-ble-skipped'), style: t.bodySmall),
            ],
            const SizedBox(height: SlsSpace.sm),
            Wrap(
              spacing: SlsSpace.sm,
              runSpacing: SlsSpace.xs,
              children: [
                FilledButton.tonalIcon(
                  key: const Key('bt-search'),
                  onPressed: _searching ? null : _search,
                  icon: _searching
                      ? const SizedBox.square(
                          dimension: 16,
                          child: CircularProgressIndicator(strokeWidth: 2),
                        )
                      : const Icon(Icons.bluetooth_searching_rounded),
                  label: Text(_searching ? l.btSearching : l.btSearchNearby),
                ),
                TextButton.icon(
                  key: const Key('bt-refresh'),
                  onPressed: () => ref.invalidate(pairedBluetoothProvider),
                  icon: const Icon(Icons.refresh_rounded),
                  label: Text(l.rescan),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}
