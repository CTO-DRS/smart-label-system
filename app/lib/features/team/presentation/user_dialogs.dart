import 'package:flutter/material.dart';
import 'package:sls_team/sls_team.dart';

import '../../../shared/l10n/gen/app_localizations.dart';
import 'pin_field.dart';

/// Name, role and PIN (twice) for a new user, or the first admin when
/// [fixedRole] is set.
class UserForm extends StatefulWidget {
  const UserForm({super.key, required this.onSubmit, this.fixedRole, this.submitLabel});
  final Future<String?> Function(String name, Role role, String pin) onSubmit;
  final Role? fixedRole;
  final String? submitLabel;
  @override
  State<UserForm> createState() => _UserFormState();
}

class _UserFormState extends State<UserForm> {
  final _name = TextEditingController(), _pin = TextEditingController();
  final _pin2 = TextEditingController();
  late Role _role = widget.fixedRole ?? Role.operator;
  String? _error;
  var _busy = false;

  @override
  void dispose() {
    _name.dispose();
    _pin.dispose();
    _pin2.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    final l = AppLocalizations.of(context);
    String? e;
    if (_name.text.trim().isEmpty) e = l.teamNameRequired;
    e ??= newPinError(l, _pin.text);
    if (e == null && _pin.text != _pin2.text) e = l.teamPinMismatch;
    if (e != null) return setState(() => _error = e);
    setState(() => _busy = true);
    final err = await widget.onSubmit(_name.text.trim(), _role, _pin.text);
    if (mounted) {
      setState(() {
        _busy = false;
        _error = err;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    return Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        TextField(
          key: const Key('user-name'),
          controller: _name,
          maxLength: 40,
          decoration: InputDecoration(labelText: l.teamName, counterText: ''),
        ),
        if (widget.fixedRole == null) ...[
          const SizedBox(height: 12),
          SegmentedButton<Role>(
            key: const Key('user-role'),
            segments: [for (final r in Role.values) ButtonSegment(value: r, label: Text(r.ar))],
            selected: {_role},
            onSelectionChanged: (s) => setState(() => _role = s.first),
          ),
        ],
        const SizedBox(height: 12),
        PinField(key: const Key('user-pin'), controller: _pin, label: l.teamPin),
        PinField(key: const Key('user-pin2'), controller: _pin2, label: l.teamPinAgain),
        Text(l.teamPinRule, style: Theme.of(context).textTheme.bodySmall),
        if (_error != null) ...[
          const SizedBox(height: 8),
          Text(
            _error!,
            key: const Key('user-error'),
            style: TextStyle(color: Theme.of(context).colorScheme.error),
          ),
        ],
        const SizedBox(height: 12),
        FilledButton(
          key: const Key('user-submit'),
          onPressed: _busy ? null : _submit,
          child: Text(widget.submitLabel ?? l.teamAddUser),
        ),
      ],
    );
  }
}

/// Arabic text for a refused team change.
String teamErrorText(AppLocalizations l, Object e) => switch (e) {
  TeamException(code: 'last_admin') => l.teamLastAdmin,
  TeamException(code: 'name') => l.teamNameTaken,
  TeamException(code: 'bad_pin') => l.teamPinRule,
  TeamException(code: 'forbidden') => l.teamForbidden,
  _ => l.operationFailed('$e'),
};

/// A dialog around [UserForm]; returns true when a user was added.
Future<bool?> showAddUser(
  BuildContext context,
  Future<void> Function(String name, Role role, String pin) add,
) => showDialog<bool>(
  context: context,
  builder: (c) {
    final l = AppLocalizations.of(c);
    return AlertDialog(
      title: Text(l.teamAddUser),
      content: SizedBox(
        width: 420,
        child: UserForm(
          onSubmit: (n, r, p) async {
            try {
              await add(n, r, p);
              if (c.mounted) Navigator.pop(c, true);
              return null;
            } on Object catch (e) {
              return teamErrorText(l, e);
            }
          },
        ),
      ),
    );
  },
);

/// New PIN (twice) for a user.
Future<String?> askNewPin(BuildContext context) => showDialog<String>(
  context: context,
  builder: (c) {
    final l = AppLocalizations.of(c);
    final a = TextEditingController(), b = TextEditingController();
    String? err;
    return StatefulBuilder(
      builder: (c, set) => AlertDialog(
        title: Text(l.teamChangePin),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            PinField(key: const Key('newpin-1'), controller: a, label: l.teamNewPin),
            PinField(key: const Key('newpin-2'), controller: b, label: l.teamPinAgain),
            if (err != null) Text(err!, style: TextStyle(color: Theme.of(c).colorScheme.error)),
          ],
        ),
        actions: [
          TextButton(onPressed: () => Navigator.pop(c), child: Text(l.cancel)),
          FilledButton(
            key: const Key('newpin-ok'),
            onPressed: () {
              final e = newPinError(l, a.text) ?? (a.text != b.text ? l.teamPinMismatch : null);
              if (e != null) return set(() => err = e);
              Navigator.pop(c, a.text);
            },
            child: Text(l.save),
          ),
        ],
      ),
    );
  },
);
