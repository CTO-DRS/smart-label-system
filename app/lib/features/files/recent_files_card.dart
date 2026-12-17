import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../designsystem/components.dart';
import '../../designsystem/surfaces.dart';
import '../../designsystem/tokens.dart';
import '../../shared/l10n/gen/app_localizations.dart';
import 'file_open_service.dart';
import 'recent_files.dart';

/// «ملفات حديثة» on Home: the last files opened or dropped; one tap opens
/// a file again. Hidden while empty.
class RecentFilesCard extends ConsumerWidget {
  const RecentFilesCard({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final files = ref.watch(recentFilesProvider).value ?? const <RecentFile>[];
    if (files.isEmpty) return const SizedBox.shrink();
    final l = AppLocalizations.of(context);
    final location = GoRouterState.of(context).uri.path;
    return Column(
      key: const Key('recent-files'),
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        SectionHeader(l.recentFiles),
        SlsCard(
          padding: const EdgeInsets.symmetric(vertical: SlsSpace.xs),
          child: Column(
            children: [
              for (final f in files.take(5))
                ListTile(
                  key: Key('recent-file-${f.name}'),
                  dense: true,
                  leading: Icon(switch (f.kind) {
                    RecentKind.design => Icons.label_outline_rounded,
                    RecentKind.data => Icons.table_chart_outlined,
                    RecentKind.image => Icons.image_outlined,
                  }),
                  title: Text(f.name, maxLines: 1, overflow: TextOverflow.ellipsis),
                  subtitle: Text(
                    f.path,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    textDirection: TextDirection.ltr,
                  ),
                  onTap: () => FileOpener(context, ref, location: location).openPath(f.path),
                ),
            ],
          ),
        ),
      ],
    );
  }
}
