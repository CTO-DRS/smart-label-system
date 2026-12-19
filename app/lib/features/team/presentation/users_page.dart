import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:sls_team/sls_team.dart';

import '../../../designsystem/components.dart';
import '../../../designsystem/tokens.dart';
import '../../../shared/l10n/gen/app_localizations.dart';
import '../application/team_controller.dart';
import 'approval_policy_card.dart';
import 'recovery_dialogs.dart';
import 'user_dialogs.dart';

/// «المستخدمون والصلاحيات» (admin): turn roles on, add users, change roles
/// and PINs, the approval policy, a new recovery code, roles off.
class UsersPage extends ConsumerWidget {
  const UsersPage({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l = AppLocalizations.of(context);
    final t = Theme.of(context);
    final team = ref.watch(teamProvider);
    final ctrl = ref.read(teamProvider.notifier);
    void toast(String m) => ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(m)));
    Future<void> guard(Future<void> Function() f) async {
      try {
        await f();
      } on Object catch (e) {
        if (context.mounted) toast(teamErrorText(l, e));
      }
    }

    return Scaffold(
      appBar: AppBar(
        title: Text(l.teamUsersTitle),
        leading: IconButton(
          tooltip: MaterialLocalizations.of(context).backButtonTooltip,
          icon: const BackButtonIcon(),
          onPressed: () => context.go('/settings'),
        ),
        actions: [
          if (team.on)
            IconButton(
              key: const Key('team-audit'),
              tooltip: l.auditTitle,
              onPressed: () => context.go('/team/audit'),
              icon: const Icon(Icons.receipt_long_outlined),
            ),
        ],
      ),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(SlsSpace.lg, SlsSpace.lg, SlsSpace.lg, 120),
        children: [
          Text(l.teamIntro, style: t.textTheme.bodyMedium),
          const SizedBox(height: SlsSpace.lg),
          if (!team.on)
            Card(
              child: Padding(
                padding: const EdgeInsets.all(SlsSpace.lg),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    Text(l.teamEnableTitle, style: t.textTheme.titleMedium),
                    const SizedBox(height: SlsSpace.sm),
                    UserForm(
                      fixedRole: Role.admin,
                      submitLabel: l.teamEnable,
                      onSubmit: (name, _, pin) async {
                        try {
                          final code = await ctrl.enable(name, pin);
                          if (context.mounted) await showRecoveryCode(context, code);
                          return null;
                        } on Object catch (e) {
                          return teamErrorText(l, e);
                        }
                      },
                    ),
                  ],
                ),
              ),
            )
          else ...[
            SectionHeader(l.teamUsers),
            for (final u in team.users)
              Card(
                key: Key('user-${u.name}'),
                child: ListTile(
                  leading: Icon(
                    u.role == Role.admin
                        ? Icons.admin_panel_settings_outlined
                        : u.role == Role.supervisor
                        ? Icons.verified_user_outlined
                        : Icons.person_outline_rounded,
                  ),
                  title: Text(u.name),
                  subtitle: Text(
                    u.id == team.current?.id ? '${u.role.ar} · ${l.teamYou}' : u.role.ar,
                  ),
                  trailing: PopupMenuButton<String>(
                    key: Key('user-menu-${u.name}'),
                    onSelected: (v) => guard(() async {
                      if (v == 'pin') {
                        final pin = await askNewPin(context);
                        if (pin != null) await ctrl.changePin(u.id, pin);
                      } else if (v == 'remove') {
                        await ctrl.removeUser(u.id);
                      } else {
                        await ctrl.setRole(u.id, Role.values.byName(v));
                      }
                    }),
                    itemBuilder: (_) => [
                      for (final r in Role.values)
                        if (r != u.role)
                          PopupMenuItem(value: r.name, child: Text(l.teamMakeRole(r.ar))),
                      PopupMenuItem(value: 'pin', child: Text(l.teamChangePin)),
                      PopupMenuItem(value: 'remove', child: Text(l.delete)),
                    ],
                  ),
                ),
              ),
            const SizedBox(height: SlsSpace.sm),
            Align(
              alignment: AlignmentDirectional.centerStart,
              child: FilledButton.icon(
                key: const Key('team-add'),
                onPressed: () => showAddUser(context, (n, r, p) => ctrl.addUser(n, r, p)),
                icon: const Icon(Icons.person_add_alt_rounded),
                label: Text(l.teamAddUser),
              ),
            ),
            const SizedBox(height: SlsSpace.xl),
            const ApprovalPolicyCard(),
            const SizedBox(height: SlsSpace.xl),
            SectionHeader(l.teamRecoveryTitle),
            Text(l.teamRecoveryExplain, style: t.textTheme.bodySmall),
            const SizedBox(height: SlsSpace.sm),
            Wrap(
              spacing: SlsSpace.sm,
              runSpacing: SlsSpace.sm,
              children: [
                OutlinedButton.icon(
                  key: const Key('team-renew-code'),
                  onPressed: () => guard(() async {
                    final code = await ctrl.renewRecovery();
                    if (context.mounted) await showRecoveryCode(context, code);
                  }),
                  icon: const Icon(Icons.key_rounded),
                  label: Text(l.teamRenewCode),
                ),
                TextButton.icon(
                  key: const Key('team-disable'),
                  onPressed: () => guard(() async {
                    final ok = await confirmDialog(context, l.teamDisable, l.teamDisableConfirm);
                    if (ok) await ctrl.disable();
                  }),
                  icon: const Icon(Icons.no_accounts_outlined),
                  label: Text(l.teamDisable),
                ),
              ],
            ),
          ],
        ],
      ),
    );
  }
}

Future<bool> confirmDialog(BuildContext context, String title, String body) async =>
    await showDialog<bool>(
      context: context,
      builder: (c) => AlertDialog(
        title: Text(title),
        content: Text(body),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(c, false),
            child: Text(AppLocalizations.of(c).cancel),
          ),
          FilledButton(
            key: const Key('confirm-ok'),
            onPressed: () => Navigator.pop(c, true),
            child: Text(title),
          ),
        ],
      ),
    ) ??
    false;
