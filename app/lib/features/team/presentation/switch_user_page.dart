import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:sls_team/sls_team.dart';

import '../../../designsystem/tokens.dart';
import '../../../shared/l10n/gen/app_localizations.dart';
import '../application/team_controller.dart';
import 'approval_dialog.dart' show loginErrorText;
import 'pin_field.dart';
import 'recovery_dialogs.dart';

/// «تبديل المستخدم»: pick a user, type the PIN. Shown at launch while roles
/// are on, and when a page needs a permission the user lacks ([need]).
class SwitchUserPage extends ConsumerStatefulWidget {
  const SwitchUserPage({super.key, this.need, this.from});
  final Permission? need;
  final String? from;
  @override
  ConsumerState<SwitchUserPage> createState() => _SwitchUserPageState();
}

class _SwitchUserPageState extends ConsumerState<SwitchUserPage> {
  String? _user, _error;
  final _pin = TextEditingController();
  var _busy = false;

  @override
  void dispose() {
    _pin.dispose();
    super.dispose();
  }

  Future<void> _signIn() async {
    final id = _user;
    if (id == null || _pin.text.isEmpty) return;
    final l = AppLocalizations.of(context);
    setState(() => _busy = true);
    final r = await ref.read(teamProvider.notifier).signIn(id, _pin.text);
    if (!mounted) return;
    _pin.clear();
    if (r.ok) {
      context.go(widget.from ?? '/');
      return;
    }
    setState(() {
      _busy = false;
      _error = loginErrorText(l, r);
    });
  }

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    final t = Theme.of(context);
    final team = ref.watch(teamProvider);
    final need = widget.need;
    return Scaffold(
      appBar: AppBar(
        title: Text(l.teamSwitchTitle),
        automaticallyImplyLeading: false,
        actions: [
          if (team.current != null)
            TextButton.icon(
              key: const Key('team-sign-out'),
              onPressed: () => ref.read(teamProvider.notifier).signOut(),
              icon: const Icon(Icons.lock_outline_rounded),
              label: Text(l.teamLock),
            ),
        ],
      ),
      body: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 520),
          child: ListView(
            padding: const EdgeInsets.all(SlsSpace.xl),
            children: [
              if (need != null)
                Card(
                  color: t.colorScheme.errorContainer,
                  child: Padding(
                    padding: const EdgeInsets.all(SlsSpace.md),
                    child: Text(
                      l.teamNeedPermission(need.ar),
                      key: const Key('team-need'),
                      style: TextStyle(color: t.colorScheme.onErrorContainer),
                    ),
                  ),
                ),
              if (team.current != null)
                Padding(
                  padding: const EdgeInsets.only(top: SlsSpace.sm),
                  child: Text(l.teamSignedInAs(team.current!.name, team.current!.role.ar)),
                ),
              const SizedBox(height: SlsSpace.lg),
              Text(l.teamWhoIsUsing, style: t.textTheme.titleMedium),
              const SizedBox(height: SlsSpace.sm),
              Wrap(
                spacing: SlsSpace.sm,
                runSpacing: SlsSpace.sm,
                children: [
                  for (final u in team.users)
                    ChoiceChip(
                      key: Key('team-user-${u.name}'),
                      avatar: Icon(_icon(u.role), size: 18),
                      label: Text('${u.name} · ${u.role.ar}'),
                      selected: _user == u.id,
                      onSelected: (_) => setState(() {
                        _user = u.id;
                        _error = null;
                      }),
                    ),
                ],
              ),
              const SizedBox(height: SlsSpace.lg),
              PinField(
                key: const Key('team-pin'),
                controller: _pin,
                label: l.teamPin,
                onSubmitted: (_) => _signIn(),
              ),
              if (_error != null)
                Padding(
                  padding: const EdgeInsets.only(top: SlsSpace.sm),
                  child: Text(
                    _error!,
                    key: const Key('team-error'),
                    style: TextStyle(color: t.colorScheme.error),
                  ),
                ),
              const SizedBox(height: SlsSpace.lg),
              FilledButton.icon(
                key: const Key('team-sign-in'),
                onPressed: _busy || _user == null ? null : _signIn,
                icon: const Icon(Icons.login_rounded),
                label: Text(l.teamSignIn),
              ),
              const SizedBox(height: SlsSpace.sm),
              TextButton(
                key: const Key('team-forgot'),
                onPressed: () => showRecoverDialog(context, ref),
                child: Text(l.teamForgotAdmin),
              ),
            ],
          ),
        ),
      ),
    );
  }

  static IconData _icon(Role r) => switch (r) {
    Role.admin => Icons.admin_panel_settings_outlined,
    Role.supervisor => Icons.verified_user_outlined,
    Role.operator => Icons.person_outline_rounded,
  };
}
