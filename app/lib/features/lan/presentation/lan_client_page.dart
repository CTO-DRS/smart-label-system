import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:sls_core/sls_core.dart';
import 'package:sls_lan/sls_lan.dart';

import '../../../app/providers.dart';
import '../../../designsystem/tokens.dart';
import '../../../shared/secure/secret_store.dart';
import '../../../shared/l10n/gen/app_localizations.dart';
import '../../scan/barcode_scanner.dart';
import '../application/lan_client_service.dart';
import 'lan_connect_form.dart';
import 'lan_errors.dart';
import '../../team/presentation/approval_dialog.dart';

/// «اطبع عبر الحاسوب» (Android): pair with a PC running «مضيف طباعة» by
/// QR or address + PIN, pick one of its printers and send the label,
/// rendered here at that printer's resolution.
class LanClientPage extends ConsumerStatefulWidget {
  const LanClientPage({super.key, required this.designId});
  final String designId;

  @override
  ConsumerState<LanClientPage> createState() => _LanClientPageState();
}

class _LanClientPageState extends ConsumerState<LanClientPage> {
  LabelDocument? _doc;
  LanClient? _client;
  List<LanPrinter>? _printers;
  LanPrinter? _printer;
  var _copies = 1;
  var _busy = false;
  String? _error, _done;

  @override
  void initState() {
    super.initState();
    _init();
  }

  @override
  void dispose() {
    _client?.close();
    super.dispose();
  }

  Future<void> _init() async {
    final doc = await ref.read(designRepositoryProvider).load(widget.designId);
    final saved = await SavedLanHost.load(
      ref.read(settingsRepositoryProvider),
      ref.read(secretStoreProvider),
    );
    if (!mounted) return;
    setState(() => _doc = doc);
    if (saved != null) {
      final c = ref.read(lanClientFactoryProvider)(saved.host, saved.port)
        ..deviceId = saved.deviceId
        ..secret = saved.secret
        ..hostName = saved.name;
      await _run(() => _loadPrinters(c), forgetOnAuth: true);
    }
  }

  Future<void> _run(Future<void> Function() f, {bool forgetOnAuth = false}) async {
    setState(() {
      _busy = true;
      _error = null;
      _done = null;
    });
    try {
      await f();
    } on LanException catch (e) {
      if (forgetOnAuth && e.code == LanError.unauthorized) {
        await SavedLanHost.clear(
          ref.read(settingsRepositoryProvider),
          ref.read(secretStoreProvider),
        );
      }
      if (mounted) setState(() => _error = lanErrorText(AppLocalizations.of(context), e));
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  Future<void> _loadPrinters(LanClient c) async {
    final list = await c.printers();
    if (!mounted) return;
    _client?.close();
    setState(() {
      _client = c;
      _printers = list;
      _printer = list.where((p) => p.isDefault).firstOrNull ?? list.firstOrNull;
    });
  }

  Future<void> _connect(PairingPayload p) => _run(() async {
    final c = ref.read(lanClientFactoryProvider)(p.host, p.port);
    final paired = await c.pair(p.pin, device: 'Android');
    await SavedLanHost(
      p.host,
      p.port,
      paired.deviceId,
      paired.secret,
      c.hostName ?? p.host,
    ).save(ref.read(settingsRepositoryProvider), ref.read(secretStoreProvider));
    await _loadPrinters(c);
  });

  Future<void> _scan() async {
    final raw = await ref.read(barcodeScannerProvider).scan(context);
    if (raw == null || !mounted) return;
    final p = PairingPayload.tryParse(raw);
    if (p == null) {
      setState(() => _error = AppLocalizations.of(context).lanBadQr);
      return;
    }
    await _connect(p);
  }

  Future<void> _disconnect() async {
    await SavedLanHost.clear(ref.read(settingsRepositoryProvider), ref.read(secretStoreProvider));
    _client?.close();
    setState(() {
      _client = null;
      _printers = null;
      _printer = null;
    });
  }

  Future<void> _send() async {
    final ok = await ensureApproved(
      context,
      ref,
      labels: _copies,
      designId: widget.designId,
      title: _doc?.name,
    );
    if (ok && mounted) await _sendNow();
  }

  Future<void> _sendNow() => _run(() async {
    final l = AppLocalizations.of(context);
    final job = await buildLanJob(_doc!, _printer!, _copies, ref.read(lanRendererProvider));
    await _client!.send(job);
    if (mounted) setState(() => _done = l.lanSent('$_copies', _printer!.name));
  });

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    final c = Theme.of(context).colorScheme;
    final printers = _printers;
    return Scaffold(
      appBar: AppBar(
        title: Text(l.lanPrintViaPc),
        leading: IconButton(
          tooltip: MaterialLocalizations.of(context).backButtonTooltip,
          icon: const BackButtonIcon(),
          onPressed: () => context.go('/print/${widget.designId}'),
        ),
      ),
      body: ListView(
        padding: const EdgeInsets.all(SlsSpace.xl),
        children: [
          if (_doc != null)
            Text(
              isolateSizes(_doc!.name),
              style: Theme.of(context).textTheme.titleMedium,
              maxLines: 2,
            ),
          const SizedBox(height: SlsSpace.md),
          if (printers == null)
            LanConnectForm(
              busy: _busy,
              canScan: ref.watch(barcodeScannerProvider).available,
              onScan: _scan,
              onConnect: _connect,
            )
          else ...[
            ListTile(
              key: const Key('lan-connected'),
              contentPadding: EdgeInsets.zero,
              leading: Icon(Icons.computer_rounded, color: c.primary),
              title: Text(l.lanConnectedTo(_client?.hostName ?? '')),
              trailing: TextButton(onPressed: _disconnect, child: Text(l.lanDisconnect)),
            ),
            const Divider(),
            Text(l.lanChoosePrinter, style: Theme.of(context).textTheme.titleSmall),
            if (printers.isEmpty) Text(l.lanNoPrinters, key: const Key('lan-no-printers')),
            RadioGroup<String>(
              groupValue: _printer?.id,
              onChanged: (id) => setState(() => _printer = printers.firstWhere((p) => p.id == id)),
              child: Column(
                children: [
                  for (final p in printers)
                    RadioListTile<String>(
                      key: Key('lan-printer-${p.id}'),
                      value: p.id,
                      title: Text(p.name),
                      subtitle: Text('\u2066${p.dpi} dpi\u2069'),
                    ),
                ],
              ),
            ),
            Row(
              children: [
                Text(l.copies),
                IconButton(
                  tooltip: AppLocalizations.of(context).semCopiesLess,
                  icon: const Icon(Icons.remove),
                  onPressed: _copies > 1 ? () => setState(() => _copies--) : null,
                ),
                Text('$_copies', key: const Key('lan-copies')),
                IconButton(
                  tooltip: AppLocalizations.of(context).semCopiesMore,
                  icon: const Icon(Icons.add),
                  onPressed: _copies < lanMaxCopies ? () => setState(() => _copies++) : null,
                ),
              ],
            ),
            const SizedBox(height: SlsSpace.md),
            FilledButton.icon(
              key: const Key('lan-send'),
              onPressed: _busy || _printer == null || _doc == null ? null : _send,
              icon: const Icon(Icons.print_rounded),
              label: Text(l.lanSend),
            ),
          ],
          const SizedBox(height: SlsSpace.md),
          if (_busy) const LinearProgressIndicator(),
          if (_error != null)
            Text(
              _error!,
              key: const Key('lan-error'),
              style: TextStyle(color: c.error),
            ),
          if (_done != null)
            Text(
              _done!,
              key: const Key('lan-done'),
              style: TextStyle(color: c.primary),
            ),
        ],
      ),
    );
  }
}
