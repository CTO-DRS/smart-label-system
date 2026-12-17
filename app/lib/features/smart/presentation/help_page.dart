import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../designsystem/tokens.dart';
import '../../../shared/l10n/gen/app_localizations.dart';
import '../application/smart_providers.dart';

/// /help: offline help center with normalized Arabic/English search.
class HelpPage extends ConsumerStatefulWidget {
  const HelpPage({super.key});
  @override
  ConsumerState<HelpPage> createState() => _HelpPageState();
}

class _HelpPageState extends ConsumerState<HelpPage> {
  String _q = '';

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    final lang = Localizations.localeOf(context).languageCode;
    final help = ref.watch(helpCenterProvider).value;
    final list = help?.search(_q) ?? const [];
    return Scaffold(
      appBar: AppBar(title: Text(l.helpCenter)),
      body: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 720),
          child: ListView(
            padding: const EdgeInsets.all(SlsSpace.xl),
            children: [
              TextField(
                key: const Key('help-search'),
                onChanged: (v) => setState(() => _q = v),
                decoration: InputDecoration(
                  hintText: l.helpSearchHint,
                  prefixIcon: const Icon(Icons.search_rounded),
                ),
              ),
              const SizedBox(height: SlsSpace.lg),
              if (help != null && list.isEmpty) Text(l.helpNoResults, key: const Key('help-empty')),
              for (final a in list)
                Card(
                  key: Key('help-${a.id}'),
                  child: ExpansionTile(
                    title: Text(a.title.of(lang)),
                    childrenPadding: const EdgeInsets.fromLTRB(
                      SlsSpace.lg,
                      0,
                      SlsSpace.lg,
                      SlsSpace.lg,
                    ),
                    expandedCrossAxisAlignment: CrossAxisAlignment.start,
                    children: [Text(a.body.of(lang))],
                  ),
                ),
            ],
          ),
        ),
      ),
    );
  }
}
