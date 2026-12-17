import 'package:flutter/material.dart';

import '../../../designsystem/surfaces.dart';
import '../../../designsystem/tokens.dart';
import '../../../shared/l10n/gen/app_localizations.dart';
import '../application/printer_discovery.dart';
import 'printer_language_ui.dart';

/// One found printer with its suggested language and confidence.
class FoundPrinterCard extends StatelessWidget {
  const FoundPrinterCard(this.d, {super.key, required this.onTap});
  final DiscoveredPrinter d;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    final t = Theme.of(context).textTheme;
    final f = d.found, s = d.suggestion;
    final (icon, source) = switch (f.source) {
      DiscoverySource.windows => (Icons.print_rounded, l.sourceWindows),
      DiscoverySource.usb => (Icons.usb_rounded, l.sourceUsb),
      DiscoverySource.network => (Icons.lan_outlined, l.sourceNetwork),
      DiscoverySource.bluetooth => (Icons.bluetooth_rounded, l.sourceBluetooth),
    };
    final detail = [
      source,
      if (f.driverName?.isNotEmpty == true) f.driverName!,
      // LTR isolate: a MAC address must keep its order in Arabic text.
      if (f.source == DiscoverySource.bluetooth && f.address != f.name) '\u2066${f.address}\u2069',
    ].join(' · ');
    return SlsCard(
      key: Key('found-${f.name}'),
      onTap: onTap,
      child: Row(
        children: [
          IconBadge(icon),
          const SizedBox(width: SlsSpace.md),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(f.name, style: t.titleMedium),
                Text(detail, style: t.bodySmall),
                const SizedBox(height: SlsSpace.xs),
                Wrap(
                  spacing: SlsSpace.sm,
                  runSpacing: SlsSpace.xs,
                  crossAxisAlignment: WrapCrossAlignment.center,
                  children: [
                    SpecChip(
                      l.suggestedLanguage(languageLabel(l, s.language)),
                      icon: Icons.auto_awesome_rounded,
                    ),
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
          const Icon(Icons.chevron_right_rounded),
        ],
      ),
    );
  }
}
