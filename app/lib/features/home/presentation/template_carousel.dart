import 'package:flutter/material.dart';
import 'package:sls_layout/sls_layout.dart';

import '../../../designsystem/brand.dart';
import '../../../designsystem/label_preview.dart';
import '../../../designsystem/tokens.dart';
import '../../../shared/l10n/gen/app_localizations.dart';

/// Horizontal carousel of suggested templates, each a real rendering on
/// thermal paper.
class TemplateCarousel extends StatelessWidget {
  const TemplateCarousel({super.key, required this.templates, required this.onPick});
  final List<LabelTemplate> templates;
  final void Function(LabelTemplate t) onPick;

  @override
  Widget build(BuildContext context) {
    final ar = Localizations.localeOf(context).languageCode == 'ar';
    final c = Theme.of(context).colorScheme;
    final t = Theme.of(context).textTheme;
    return SizedBox(
      height: 176,
      child: ListView.separated(
        padding: const EdgeInsets.symmetric(horizontal: SlsSpace.xl),
        scrollDirection: Axis.horizontal,
        itemCount: templates.length,
        separatorBuilder: (_, _) => const SizedBox(width: SlsSpace.md),
        itemBuilder: (_, i) {
          final tpl = templates[i];
          final doc = tpl.instantiate(id: 'preview-${tpl.id}');
          return PressableScale(
            key: ValueKey('tpl-${tpl.id}'),
            semanticLabel: ar ? tpl.nameAr : tpl.nameEn,
            onTap: () => onPick(tpl),
            child: Container(
              width: 196,
              decoration: BoxDecoration(
                color: c.surfaceContainerLow,
                borderRadius: BorderRadius.circular(SlsRadius.lg),
                border: Border.all(color: c.outlineVariant),
              ),
              clipBehavior: Clip.antiAlias,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Expanded(
                    child: Container(
                      color: c.surfaceContainerHigh,
                      padding: const EdgeInsets.all(SlsSpace.sm),
                      child: Hero(
                        tag: 'tpl-${tpl.id}',
                        child: LabelPreview(document: doc),
                      ),
                    ),
                  ),
                  Padding(
                    padding: const EdgeInsets.symmetric(
                      horizontal: SlsSpace.md,
                      vertical: SlsSpace.sm,
                    ),
                    child: Row(
                      children: [
                        Expanded(
                          child: Text(
                            ar ? tpl.nameAr : tpl.nameEn,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: t.titleSmall,
                          ),
                        ),
                        Flexible(
                          child: Text(
                            tpl.sizeLabel.replaceFirst(
                              ' mm',
                              ' ${AppLocalizations.of(context).mm}',
                            ),
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: t.labelSmall,
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          );
        },
      ),
    );
  }
}
