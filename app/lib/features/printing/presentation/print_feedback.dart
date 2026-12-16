import 'package:flutter/material.dart';
import 'package:sls_printing/sls_printing.dart';

import '../../../shared/l10n/gen/app_localizations.dart';

/// Human message for a failed prepare/print.
String printErrorText(AppLocalizations l, Object e) => switch (e) {
  PlanningException(:final message) => l.planError(message),
  TransportException(:final message) => l.printFailed(message),
  _ => l.printFailed('$e'),
};

void showSnack(BuildContext context, String text) =>
    ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(text)));
