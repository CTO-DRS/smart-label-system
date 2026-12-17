import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../designsystem/tokens.dart';
import '../../../shared/l10n/gen/app_localizations.dart';
import '../application/smart_providers.dart';

/// The «?» on every page: a short sheet with this screen's article and a
/// link to the help center.
class HelpButton extends ConsumerWidget {
  const HelpButton({super.key, required this.screen});
  final String screen;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l = AppLocalizations.of(context);
    return IconButton(
      key: Key('help-$screen'),
      tooltip: l.help,
      icon: const Icon(Icons.help_outline_rounded),
      onPressed: () async {
        final help = await ref.read(helpCenterProvider.future);
        if (!context.mounted) return;
        final lang = Localizations.localeOf(context).languageCode;
        final a = help.forScreen(screen) ?? help.byId('first_label');
        final t = Theme.of(context).textTheme;
        await showModalBottomSheet<void>(
          context: context,
          showDragHandle: true,
          builder: (sheet) => SafeArea(
            child: Padding(
              padding: const EdgeInsets.fromLTRB(SlsSpace.xl, 0, SlsSpace.xl, SlsSpace.xl),
              child: Column(
                key: const Key('help-sheet'),
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  if (a != null) ...[
                    Text(a.title.of(lang), style: t.titleLarge),
                    const SizedBox(height: SlsSpace.sm),
                    Text(a.body.of(lang), style: t.bodyMedium),
                    const SizedBox(height: SlsSpace.lg),
                  ],
                  FilledButton.tonalIcon(
                    key: const Key('open-help-center'),
                    onPressed: () {
                      Navigator.of(sheet).pop();
                      context.push('/help');
                    },
                    icon: const Icon(Icons.menu_book_rounded),
                    label: Text(l.helpCenter),
                  ),
                ],
              ),
            ),
          ),
        );
      },
    );
  }
}
