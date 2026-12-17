import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../app/router.dart';
import '../../../designsystem/brand.dart';
import '../../../designsystem/tokens.dart';
import '../../../shared/l10n/gen/app_localizations.dart';
import '../../ocr/photo_text_reader.dart';
import 'home_actions.dart';

enum CreateChoice { blank, template, assistant, data, photo }

/// Bottom sheet behind the "+" button: the ways to start («من صورة» on
/// Android only).
Future<void> showCreateSheet(BuildContext context, WidgetRef ref) async {
  final l = AppLocalizations.of(context);
  final photo = ref.read(photoTextReaderProvider).available;
  final choice = await showModalBottomSheet<CreateChoice>(
    context: context,
    builder: (ctx) => SafeArea(
      child: Padding(
        padding: const EdgeInsets.fromLTRB(SlsSpace.xl, 0, SlsSpace.xl, SlsSpace.xl),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Text(l.createWhat, style: Theme.of(ctx).textTheme.titleLarge),
            const SizedBox(height: SlsSpace.lg),
            for (final (c, icon, title, sub) in [
              (CreateChoice.blank, Icons.crop_landscape_rounded, l.newBlankLabel, l.newLabelSub),
              (
                CreateChoice.template,
                Icons.auto_awesome_mosaic_rounded,
                l.fromTemplate,
                l.templates,
              ),
              (CreateChoice.assistant, Icons.auto_awesome_rounded, l.assistant, l.askAssistant),
              (CreateChoice.data, Icons.table_chart_rounded, l.importData, l.importDataSub),
              if (photo)
                (CreateChoice.photo, Icons.document_scanner_rounded, l.fromPhoto, l.fromPhotoSub),
            ])
              Padding(
                padding: const EdgeInsets.only(bottom: SlsSpace.sm),
                child: _Option(
                  key: Key('create-${c.name}'),
                  icon: icon,
                  title: title,
                  subtitle: sub,
                  accent: c == CreateChoice.assistant,
                  onTap: () => Navigator.pop(ctx, c),
                ),
              ),
          ],
        ),
      ),
    ),
  );
  if (choice == null || !context.mounted) return;
  switch (choice) {
    case CreateChoice.blank:
      await HomeActions(context, ref).newBlank();
    case CreateChoice.template:
      context.go(Routes.templates);
    case CreateChoice.assistant:
      context.push(Routes.assistant);
    case CreateChoice.data:
      context.go(Routes.data);
    case CreateChoice.photo:
      context.go('/ocr');
  }
}

class _Option extends StatelessWidget {
  const _Option({
    super.key,
    required this.icon,
    required this.title,
    required this.subtitle,
    required this.onTap,
    this.accent = false,
  });
  final IconData icon;
  final String title, subtitle;
  final VoidCallback onTap;
  final bool accent;

  @override
  Widget build(BuildContext context) {
    final c = Theme.of(context).colorScheme;
    final t = Theme.of(context).textTheme;
    final badge = SizedBox(
      width: 44,
      height: 44,
      child: Icon(icon, color: accent ? SlsColors.ink : c.primary),
    );
    return PressableScale(
      onTap: onTap,
      semanticLabel: title,
      child: Container(
        padding: const EdgeInsets.all(SlsSpace.md),
        decoration: BoxDecoration(
          color: c.surfaceContainerHigh,
          borderRadius: BorderRadius.circular(SlsRadius.lg),
        ),
        child: Row(
          children: [
            accent
                ? AccentSurface(radius: SlsRadius.md, child: badge)
                : DecoratedBox(
                    decoration: BoxDecoration(
                      color: c.primary.withValues(alpha: 0.12),
                      borderRadius: BorderRadius.circular(SlsRadius.md),
                    ),
                    child: badge,
                  ),
            const SizedBox(width: SlsSpace.md),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(title, style: t.titleMedium),
                  Text(subtitle, style: t.bodySmall),
                ],
              ),
            ),
            Icon(
              Directionality.of(context) == TextDirection.rtl
                  ? Icons.chevron_left_rounded
                  : Icons.chevron_right_rounded,
              color: c.onSurfaceVariant,
            ),
          ],
        ),
      ),
    );
  }
}
