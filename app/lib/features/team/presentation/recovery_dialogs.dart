import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../shared/l10n/gen/app_localizations.dart';
import '../application/team_controller.dart';
import 'approval_dialog.dart' show loginErrorText;
import 'pin_field.dart';

/// Shows the admin recovery code **once** (it is stored only as a hash).
Future<void> showRecoveryCode(BuildContext context, String code) => showDialog<void>(
  context: context,
  barrierDismissible: false,
  builder: (c) {
    final l = AppLocalizations.of(c);
    return AlertDialog(
      key: const Key('recovery-code-dialog'),
      title: Text(l.teamRecoveryTitle),
      content: SizedBox(
        width: 420,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Text(l.teamRecoveryBody),
            const SizedBox(height: 16),
            SelectableText(
              code,
              key: const Key('recovery-code'),
              textAlign: TextAlign.center,
              textDirection: TextDirection.ltr,
              style: Theme.of(c).textTheme.headlineSmall?.copyWith(letterSpacing: 2),
            ),
          ],
        ),
      ),
      actions: [
        TextButton(
          onPressed: () => Clipboard.setData(ClipboardData(text: code)),
          child: Text(l.copy),
        ),
        FilledButton(
          key: const Key('recovery-saved'),
          onPressed: () => Navigator.pop(c),
          child: Text(l.teamRecoverySaved),
        ),
      ],
    );
  },
);

/// «نسيت رمز المدير؟»: recovery code + new admin PIN.
Future<void> showRecoverDialog(BuildContext context, WidgetRef ref) async {
  final newCode = await showDialog<String>(context: context, builder: (_) => const _Recover());
  if (newCode == null || !context.mounted) return;
  await showRecoveryCode(context, newCode);
  if (context.mounted) context.go('/');
}

class _Recover extends ConsumerStatefulWidget {
  const _Recover();
  @override
  ConsumerState<_Recover> createState() => _RecoverState();
}

class _RecoverState extends ConsumerState<_Recover> {
  final _code = TextEditingController(), _pin = TextEditingController();
  String? _error;
  var _busy = false;

  @override
  void dispose() {
    _code.dispose();
    _pin.dispose();
    super.dispose();
  }

  Future<void> _go() async {
    final l = AppLocalizations.of(context);
    final bad = newPinError(l, _pin.text);
    if (bad != null) return setState(() => _error = bad);
    setState(() => _busy = true);
    final r = await ref.read(teamProvider.notifier).recover(_code.text, _pin.text);
    if (!mounted) return;
    if (r.result.ok) return Navigator.pop(context, r.newCode);
    setState(() {
      _busy = false;
      _error = loginErrorText(l, r.result);
    });
  }

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    return AlertDialog(
      key: const Key('recover-dialog'),
      title: Text(l.teamForgotAdmin),
      content: SizedBox(
        width: 420,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Text(l.teamRecoverHelp),
            const SizedBox(height: 12),
            TextField(
              key: const Key('recover-code'),
              controller: _code,
              textDirection: TextDirection.ltr,
              decoration: InputDecoration(labelText: l.teamRecoveryTitle),
            ),
            const SizedBox(height: 12),
            PinField(key: const Key('recover-pin'), controller: _pin, label: l.teamNewPin),
            if (_error != null) ...[
              const SizedBox(height: 8),
              Text(_error!, style: TextStyle(color: Theme.of(context).colorScheme.error)),
            ],
          ],
        ),
      ),
      actions: [
        TextButton(onPressed: () => Navigator.pop(context), child: Text(l.cancel)),
        FilledButton(
          key: const Key('recover-ok'),
          onPressed: _busy ? null : _go,
          child: Text(l.teamRecoverReset),
        ),
      ],
    );
  }
}
