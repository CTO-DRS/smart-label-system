import '../../../shared/errors/friendly_error.dart';
import 'dart:typed_data';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:sls_lan/sls_lan.dart';
import 'package:sls_team/sls_team.dart';

import '../../../app/providers.dart';
import '../../../designsystem/tokens.dart';
import '../../../shared/files/file_access.dart';
import '../../../shared/l10n/gen/app_localizations.dart';
import '../../../shared/secure/secret_store.dart';
import '../../lan/application/lan_client_service.dart';
import '../../lan/application/lan_providers.dart';
import '../../lan/presentation/lan_errors.dart';
import '../application/sync_providers.dart';
import '../application/sync_service.dart';

/// «المزامنة بين الأجهزة»: shared folder or USB file, and the PC over LAN.
class SyncPage extends ConsumerStatefulWidget {
  const SyncPage({super.key});
  @override
  ConsumerState<SyncPage> createState() => _SyncPageState();
}

class _SyncPageState extends ConsumerState<SyncPage> {
  String? _folder, _result;
  var _busy = false;

  SyncService get _s => ref.read(syncServiceProvider);

  @override
  void initState() {
    super.initState();
    ref.read(settingsRepositoryProvider).readString(SyncService.folderKey).then((f) {
      if (mounted) setState(() => _folder = f);
    });
  }

  Future<void> _run(Future<String> Function(AppLocalizations l) f) async {
    final l = AppLocalizations.of(context);
    setState(() => _busy = true);
    String msg;
    try {
      msg = await f(l);
    } on SyncBundleException catch (e) {
      msg = friendlyError(l, e);
    } on Object catch (e) {
      msg = l.operationFailed('$e');
    }
    if (mounted) {
      setState(() {
        _busy = false;
        _result = msg;
      });
    }
  }

  String _outcome(AppLocalizations l, SyncOutcome? o) =>
      o == null ? l.syncNothingNew : l.syncDone('${o.applied}', '${o.conflicts}', '${o.failed}');

  Future<void> _pickFolder() async {
    final f = await ref.read(pickSyncFolderProvider)();
    if (f == null) return;
    await ref.read(settingsRepositoryProvider).write(SyncService.folderKey, f);
    setState(() => _folder = f);
  }

  Future<String> _folderSync(AppLocalizations l) async {
    final r = await syncFolder(_s, _folder!);
    final bad = r.bad.isEmpty ? '' : '\n${l.syncSkippedFiles(r.bad.join('، '))}';
    return '${l.syncFolderFiles('${r.files}')}\n${_outcome(l, r.outcome)}$bad';
  }

  Future<String> _export(AppLocalizations l) async {
    final b = await _s.bundle();
    final saved = await ref
        .read(fileAccessProvider)
        .save(
          suggestedName: b.fileName,
          label: l.syncFiles,
          extensions: const [SyncBundle.extension],
          bytes: Uint8List.fromList(b.encode()),
          folder: 'sync',
        );
    return saved == null ? '' : l.exportedTo(saved.path);
  }

  Future<String> _import(AppLocalizations l) async {
    final f = await ref
        .read(fileAccessProvider)
        .open(label: l.syncFiles, extensions: const [SyncBundle.extension]);
    if (f == null) return '';
    return _outcome(l, await _s.importBundle(f.bytes));
  }

  Future<String> _lan(AppLocalizations l) async {
    final saved = await SavedLanHost.load(
      ref.read(settingsRepositoryProvider),
      ref.read(secretStoreProvider),
    );
    if (saved == null) return l.syncLanNotPaired;
    final c = ref.read(lanClientFactoryProvider)(saved.host, saved.port)
      ..deviceId = saved.deviceId
      ..secret = saved.secret;
    try {
      final back = await c.sync([for (final r in await _s.snapshot()) r.toJson()]);
      final o = await _s.merge([
        for (final r in back) SyncRecord.fromJson(r),
      ], from: 'lan:${saved.name}');
      return '${l.syncLanDone(saved.name)}\n${_outcome(l, o)}';
    } on LanException catch (e) {
      return e.code == LanError.syncOff ? l.syncLanOff : lanErrorText(l, e);
    } finally {
      c.close();
    }
  }

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    final t = Theme.of(context).textTheme;
    final host = ref.watch(lanHostSupportedProvider);
    final client = ref.watch(lanClientSupportedProvider);
    final allow = ref.watch(lanHostControllerProvider.select((s) => s.allowSync));
    Widget section(String title, List<Widget> body) => Padding(
      padding: const EdgeInsets.only(bottom: SlsSpace.lg),
      child: Card(
        child: Padding(
          padding: const EdgeInsets.all(SlsSpace.lg),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Text(title, style: t.titleMedium),
              const SizedBox(height: SlsSpace.sm),
              ...body,
            ],
          ),
        ),
      ),
    );
    Widget btn(String key, IconData icon, String label, VoidCallback f, {bool filled = false}) =>
        filled
        ? FilledButton.icon(
            key: Key(key),
            onPressed: _busy ? null : f,
            icon: Icon(icon),
            label: Text(label),
          )
        : OutlinedButton.icon(
            key: Key(key),
            onPressed: _busy ? null : f,
            icon: Icon(icon),
            label: Text(label),
          );
    return Scaffold(
      appBar: AppBar(
        title: Text(l.syncTitle),
        leading: IconButton(
          tooltip: MaterialLocalizations.of(context).backButtonTooltip,
          icon: const BackButtonIcon(),
          onPressed: () => context.go('/settings'),
        ),
      ),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(SlsSpace.lg, SlsSpace.lg, SlsSpace.lg, 120),
        children: [
          Text(l.syncIntro, style: t.bodyMedium),
          const SizedBox(height: SlsSpace.sm),
          Card(
            key: const Key('sync-security'),
            color: Theme.of(context).colorScheme.tertiaryContainer,
            child: Padding(
              padding: const EdgeInsets.all(SlsSpace.md),
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Icon(
                    Icons.shield_outlined,
                    color: Theme.of(context).colorScheme.onTertiaryContainer,
                  ),
                  const SizedBox(width: SlsSpace.sm),
                  Expanded(
                    child: Text(
                      l.syncSecurityNote,
                      style: t.bodySmall?.copyWith(
                        color: Theme.of(context).colorScheme.onTertiaryContainer,
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(height: SlsSpace.lg),
          section(l.syncFolderTitle, [
            Text(l.syncFolderHelp, style: t.bodySmall),
            const SizedBox(height: SlsSpace.sm),
            if (_folder != null)
              Text(
                _folder!,
                key: const Key('sync-folder'),
                textDirection: TextDirection.ltr,
                style: t.bodySmall,
              ),
            const SizedBox(height: SlsSpace.sm),
            Wrap(
              spacing: SlsSpace.sm,
              runSpacing: SlsSpace.sm,
              children: [
                btn('sync-pick', Icons.folder_open_rounded, l.syncPickFolder, _pickFolder),
                if (_folder != null)
                  btn(
                    'sync-folder-now',
                    Icons.sync_rounded,
                    l.syncNow,
                    () => _run(_folderSync),
                    filled: true,
                  ),
                btn('sync-export', Icons.upload_file_rounded, l.syncExport, () => _run(_export)),
                btn('sync-import', Icons.download_rounded, l.syncImport, () => _run(_import)),
              ],
            ),
          ]),
          if (client)
            section(l.syncLanTitle, [
              Text(l.syncLanHelp, style: t.bodySmall),
              const SizedBox(height: SlsSpace.sm),
              Align(
                alignment: AlignmentDirectional.centerStart,
                child: FilledButton.icon(
                  key: const Key('sync-lan'),
                  onPressed: _busy ? null : () => _run(_lan),
                  icon: const Icon(Icons.lan_outlined),
                  label: Text(l.syncLanNow),
                ),
              ),
            ]),
          if (host)
            section(l.syncLanTitle, [
              SwitchListTile(
                key: const Key('sync-allow'),
                contentPadding: EdgeInsets.zero,
                value: allow,
                title: Text(l.syncAllowLan),
                subtitle: Text(l.syncAllowLanHelp, style: t.bodySmall),
                onChanged: (v) => ref.read(lanHostControllerProvider.notifier).setAllowSync(v),
              ),
            ]),
          if (_busy) const LinearProgressIndicator(),
          if (_result != null && _result!.isNotEmpty)
            Card(
              key: const Key('sync-result'),
              child: Padding(padding: const EdgeInsets.all(SlsSpace.md), child: Text(_result!)),
            ),
        ],
      ),
    );
  }
}
