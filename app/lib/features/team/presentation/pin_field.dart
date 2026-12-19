import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:sls_team/sls_team.dart';

import '../../../shared/l10n/gen/app_localizations.dart';

/// A hidden 4–8 digit PIN field (digits are typed left to right).
class PinField extends StatelessWidget {
  const PinField({
    super.key,
    required this.controller,
    required this.label,
    this.onSubmitted,
    this.autofocus = false,
  });
  final TextEditingController controller;
  final String label;
  final ValueChanged<String>? onSubmitted;
  final bool autofocus;

  @override
  Widget build(BuildContext context) => TextField(
    controller: controller,
    autofocus: autofocus,
    obscureText: true,
    keyboardType: TextInputType.number,
    textDirection: TextDirection.ltr,
    maxLength: 8,
    inputFormatters: [FilteringTextInputFormatter.digitsOnly],
    decoration: InputDecoration(labelText: label, counterText: ''),
    onSubmitted: onSubmitted,
  );
}

/// Arabic reason a new PIN is refused, or null when it is fine.
String? newPinError(AppLocalizations l, String pin) => switch (checkNewPin(pin)) {
  null => null,
  PinProblem.length || PinProblem.digitsOnly => l.teamPinRule,
  PinProblem.trivial => l.teamPinTrivial,
};
