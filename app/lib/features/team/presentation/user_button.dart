import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:sls_team/sls_team.dart';

import '../../../shared/l10n/gen/app_localizations.dart';
import '../application/team_controller.dart';

/// The signed-in user with «تبديل المستخدم», «قفل» and, by permission, the
/// audit log and user management. Hidden in single-user mode.
class UserButton extends ConsumerWidget {
  const UserButton({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final team = ref.watch(teamProvider);
    final u = team.current;
    if (!team.on || u == null) return const SizedBox.shrink();
    final l = AppLocalizations.of(context);
    return PopupMenuButton<String>(
      key: const Key('user-button'),
      tooltip: l.teamSignedInAs(u.name, u.role.ar),
      icon: CircleAvatar(
        radius: 14,
        child: Text(u.name.characters.first, style: const TextStyle(fontSize: 13)),
      ),
      onSelected: (v) => switch (v) {
        'lock' => ref.read(teamProvider.notifier).signOut(),
        _ => context.go(v),
      },
      itemBuilder: (_) => [
        PopupMenuItem(enabled: false, child: Text(l.teamSignedInAs(u.name, u.role.ar))),
        PopupMenuItem(value: '/team/switch', child: Text(l.teamSwitchTitle)),
        PopupMenuItem(value: 'lock', child: Text(l.teamLock)),
        if (team.can(Permission.viewAudit))
          PopupMenuItem(value: '/team/audit', child: Text(l.auditTitle)),
        if (team.can(Permission.users))
          PopupMenuItem(value: '/team/users', child: Text(l.teamUsersTitle)),
      ],
    );
  }
}
