import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../app/router.dart';
import '../../../designsystem/components.dart';
import '../../../designsystem/label_preview.dart';
import '../../../designsystem/surfaces.dart';
import '../../../designsystem/tokens.dart';
import '../../../shared/l10n/gen/app_localizations.dart';
import '../../designs/design_service.dart';
import '../application/smart_providers.dart';

/// «قوالبي»: the user's saved templates; tapping one starts a new design.
class MyTemplatesGrid extends ConsumerWidget {
  const MyTemplatesGrid({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l = AppLocalizations.of(context);
    final list = ref.watch(userTemplatesProvider).value;
    if (list == null) return const Center(child: CircularProgressIndicator());
    if (list.isEmpty) {
      return EmptyState(
        key: const Key('my-templates-empty'),
        icon: Icons.bookmark_border_rounded,
        message: l.myTemplatesEmpty,
      );
    }
    return GridView.builder(
      key: const Key('my-templates'),
      padding: const EdgeInsets.fromLTRB(SlsSpace.xl, SlsSpace.md, SlsSpace.xl, 120),
      gridDelegate: const SliverGridDelegateWithMaxCrossAxisExtent(
        maxCrossAxisExtent: 240,
        mainAxisExtent: 200,
        crossAxisSpacing: SlsSpace.md,
        mainAxisSpacing: SlsSpace.md,
      ),
      itemCount: list.length,
      itemBuilder: (_, i) {
        final d = list[i];
        return SlsCard(
          key: Key('my-template-${d.id}'),
          padding: const EdgeInsets.all(SlsSpace.sm),
          onTap: () async {
            final id = await ref.read(designServiceProvider).createFromUserTemplate(d.id);
            if (context.mounted) context.go(Routes.editor(id));
          },
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Expanded(
                child: d.document == null
                    ? const Icon(Icons.label_outline_rounded)
                    : LabelPreview(document: d.document!),
              ),
              const SizedBox(height: SlsSpace.xs),
              Text(d.name, maxLines: 1, overflow: TextOverflow.ellipsis),
              Text(
                '${d.width ~/ 100}×${d.height ~/ 100} mm',
                style: Theme.of(context).textTheme.bodySmall,
              ),
            ],
          ),
        );
      },
    );
  }
}
