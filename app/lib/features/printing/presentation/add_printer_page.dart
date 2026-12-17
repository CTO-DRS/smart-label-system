import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:sls_core/sls_core.dart';

import '../../../designsystem/surfaces.dart';
import '../../../designsystem/tokens.dart';
import '../../../shared/l10n/gen/app_localizations.dart';
import '../application/printer_discovery.dart';
import '../application/printer_draft.dart';
import 'add_printer_configure.dart';
import 'print_feedback.dart';
import 'printer_language_ui.dart';
import '../../smart/presentation/help_button.dart';

/// Add printer, step 1: scan (Windows printers / Android USB) and suggest a
/// language per printer with its confidence, or enter a network address.
/// Picking one opens step 2 ([AddPrinterConfigure]).
class AddPrinterPage extends ConsumerStatefulWidget {
  const AddPrinterPage({super.key});

  @override
  ConsumerState<AddPrinterPage> createState() => _AddPrinterPageState();
}

class _AddPrinterPageState extends ConsumerState<AddPrinterPage> {
  final _host = TextEditingController();
  final _port = TextEditingController(text: '9100');
  PrinterDraft? _draft;

  @override
  void dispose() {
    _host.dispose();
    _port.dispose();
    super.dispose();
  }

  Future<void> _pick(DiscoveredPrinter d) async {
    final l = AppLocalizations.of(context);
    try {
      final lib = await ref.read(presetLibraryProvider.future);
      if (mounted) setState(() => _draft = PrinterDraft.fromDiscovery(d, lib));
    } on Object catch (e) {
      if (mounted) showSnack(context, l.printFailed('$e'));
    }
  }

  Future<void> _network() async {
    final host = _host.text.trim();
    if (host.isEmpty) return;
    final port = int.tryParse(normalizeDigits(_port.text.trim())) ?? 9100;
    final table = await ref.read(detectionTableProvider.future);
    await _pick(suggest(networkPrinter(host, port: port), table));
  }

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    final draft = _draft;
    if (draft != null) {
      return AddPrinterConfigure(
        initial: draft,
        onBack: () => setState(() => _draft = null),
        onDone: () => context.go('/printers'),
      );
    }
    final found = ref.watch(discoveredPrintersProvider);
    return Scaffold(
      appBar: AppBar(
        title: Text(l.addPrinter),
        actions: [
          const HelpButton(screen: 'printers'),
          IconButton(
            key: const Key('rescan'),
            tooltip: l.rescan,
            onPressed: () => ref.invalidate(discoveredPrintersProvider),
            icon: const Icon(Icons.refresh_rounded),
          ),
          const SizedBox(width: SlsSpace.sm),
        ],
      ),
      body: ListView(
        padding: const EdgeInsets.all(SlsSpace.xl),
        children: [
          Row(
            children: [
              const IconBadge(Icons.radar_rounded),
              const SizedBox(width: SlsSpace.md),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(l.scanTitle, style: Theme.of(context).textTheme.titleMedium),
                    const SizedBox(height: SlsSpace.xxs),
                    Text(l.scanHint, style: Theme.of(context).textTheme.bodySmall),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: SlsSpace.lg),
          ...found.when(
            loading: () => [
              const Padding(
                padding: EdgeInsets.all(SlsSpace.xl),
                child: Center(child: CircularProgressIndicator()),
              ),
            ],
            error: (e, _) => [Text(l.printFailed('$e'))],
            data: (list) => list.isEmpty
                ? [Text(l.scanNoneFound)]
                : [
                    for (final d in list) ...[
                      _FoundCard(d, onTap: () => _pick(d)),
                      const SizedBox(height: SlsSpace.md),
                    ],
                  ],
          ),
          const SizedBox(height: SlsSpace.lg),
          SlsCard(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    const Icon(Icons.lan_outlined),
                    const SizedBox(width: SlsSpace.sm),
                    Text(l.manualIpTitle, style: Theme.of(context).textTheme.titleSmall),
                  ],
                ),
                const SizedBox(height: SlsSpace.md),
                Row(
                  children: [
                    Expanded(
                      flex: 3,
                      child: TextField(
                        key: const Key('manual-host'),
                        controller: _host,
                        keyboardType: TextInputType.url,
                        decoration: InputDecoration(
                          labelText: l.host,
                          hintText: l.manualIpHint,
                          border: const OutlineInputBorder(),
                        ),
                      ),
                    ),
                    const SizedBox(width: SlsSpace.sm),
                    Expanded(
                      child: TextField(
                        controller: _port,
                        keyboardType: TextInputType.number,
                        decoration: InputDecoration(
                          labelText: l.port,
                          border: const OutlineInputBorder(),
                        ),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: SlsSpace.md),
                Align(
                  alignment: AlignmentDirectional.centerEnd,
                  child: FilledButton.tonal(
                    key: const Key('manual-continue'),
                    onPressed: _network,
                    child: Text(l.continueAction),
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: SlsSpace.md),
          Align(
            alignment: AlignmentDirectional.centerStart,
            child: TextButton.icon(
              key: const Key('manual-setup'),
              onPressed: () => context.go('/printers/edit/new'),
              icon: const Icon(Icons.tune_rounded),
              label: Text(l.manualSetup),
            ),
          ),
        ],
      ),
    );
  }
}

class _FoundCard extends StatelessWidget {
  const _FoundCard(this.d, {required this.onTap});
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
    };
    final detail = [source, if (f.driverName?.isNotEmpty == true) f.driverName!].join(' · ');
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
