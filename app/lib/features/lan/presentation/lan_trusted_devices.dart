import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart' as intl;
import 'package:sls_lan/sls_lan.dart';

import '../../../designsystem/tokens.dart';
import '../../../shared/l10n/gen/app_localizations.dart';
import '../application/lan_providers.dart';

/// «الأجهزة الموثوقة»: phones this PC trusts, each with «إلغاء الثقة».
class LanTrustedDevices extends ConsumerWidget {
  const LanTrustedDevices({super.key});

  Future<void> _revoke(BuildContext context, WidgetRef ref, TrustedDevice? d) async {
    final l = AppLocalizations.of(context);
    final ok = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: Text(d == null ? l.lanRevokeAll : l.lanRevoke),
        content: Text(l.lanRevokeConfirm(d?.name ?? l.lanTrustedTitle)),
        actions: [
          TextButton(onPressed: () => Navigator.pop(ctx, false), child: Text(l.cancel)),
          FilledButton(
            key: const Key('lan-revoke-ok'),
            onPressed: () => Navigator.pop(ctx, true),
            child: Text(l.lanRevoke),
          ),
        ],
      ),
    );
    if (ok == true) await ref.read(lanHostControllerProvider.notifier).revoke(d?.id);
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l = AppLocalizations.of(context);
    final t = Theme.of(context).textTheme;
    final devices = ref.watch(lanHostControllerProvider.select((s) => s.devices));
    final fmt = intl.DateFormat.yMd().add_Hm();
    return Column(
      key: const Key('lan-trusted'),
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Row(
          children: [
            Expanded(child: Text(l.lanTrustedTitle, style: t.titleSmall)),
            if (devices.length > 1)
              TextButton(
                key: const Key('lan-revoke-all'),
                onPressed: () => _revoke(context, ref, null),
                child: Text(l.lanRevokeAll),
              ),
          ],
        ),
        Text(devices.isEmpty ? l.lanTrustedNone : l.lanTrustedNote, style: t.bodySmall),
        for (final d in devices)
          ListTile(
            key: Key('lan-device-${d.id}'),
            dense: true,
            contentPadding: EdgeInsets.zero,
            leading: const Icon(Icons.smartphone_rounded),
            title: Text(d.name),
            subtitle: Text(
              [
                l.lanTrustedSince('\u2066${fmt.format(d.pairedAt.toLocal())}\u2069'),
                if (d.lastSeen != null)
                  l.lanLastSeen('\u2066${fmt.format(d.lastSeen!.toLocal())}\u2069'),
              ].join(' · '),
            ),
            trailing: TextButton(
              key: Key('lan-revoke-${d.id}'),
              onPressed: () => _revoke(context, ref, d),
              child: Text(l.lanRevoke),
            ),
          ),
        const SizedBox(height: SlsSpace.sm),
      ],
    );
  }
}
