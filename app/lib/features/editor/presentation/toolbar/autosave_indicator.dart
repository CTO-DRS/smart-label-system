import 'package:flutter/material.dart';

import '../../../../data/autosave/autosave_controller.dart';
import '../../../../shared/l10n/gen/app_localizations.dart';

/// Small status chip: saving / saved / unsaved / error.
class AutosaveIndicator extends StatelessWidget {
  const AutosaveIndicator({super.key, required this.status});
  final ValueNotifier<AutosaveStatus> status;

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    final scheme = Theme.of(context).colorScheme;
    return ValueListenableBuilder<AutosaveStatus>(
      valueListenable: status,
      builder: (context, s, _) {
        final (IconData icon, String text, Color color) = switch (s) {
          AutosaveStatus.idle ||
          AutosaveStatus.saved => (Icons.cloud_done_outlined, l.saved, scheme.primary),
          AutosaveStatus.pending => (Icons.edit_note, l.unsaved, scheme.outline),
          AutosaveStatus.saving => (Icons.sync, l.saving, scheme.outline),
          AutosaveStatus.error => (Icons.error_outline, l.saveError, scheme.error),
        };
        return Tooltip(
          message: text,
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 8),
            child: Icon(icon, key: Key('autosave-${s.name}'), color: color, size: 20),
          ),
        );
      },
    );
  }
}
