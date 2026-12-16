import 'package:flutter/material.dart';
import 'package:sls_layout/sls_layout.dart';

import '../../../designsystem/brand.dart';
import '../../../designsystem/label_preview.dart';
import '../../../designsystem/tokens.dart';
import '../../../shared/l10n/gen/app_localizations.dart';

/// Template tile: a live rendering of the template on thermal paper (same
/// painter as the editor) over the name and size.
class TemplateCard extends StatelessWidget {
  const TemplateCard({super.key, required this.template, required this.onTap});
  final LabelTemplate template;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final ar = Localizations.localeOf(context).languageCode == 'ar';
    final c = Theme.of(context).colorScheme;
    final t = Theme.of(context).textTheme;
    final doc = template.instantiate(id: 'preview');
    final name = ar ? template.nameAr : template.nameEn;
    return PressableScale(
      key: ValueKey('tpl-${template.id}'),
      semanticLabel: name,
      onTap: onTap,
      child: Container(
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
                margin: const EdgeInsets.all(SlsSpace.sm),
                decoration: BoxDecoration(
                  color: c.surfaceContainerHigh,
                  borderRadius: BorderRadius.circular(SlsRadius.md),
                ),
                child: LabelPreview(document: doc, padding: 12),
              ),
            ),
            Padding(
              padding: const EdgeInsets.fromLTRB(SlsSpace.md, 0, SlsSpace.md, SlsSpace.md),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(name, maxLines: 1, overflow: TextOverflow.ellipsis, style: t.titleSmall),
                  Text(
                    template.sizeLabel.replaceFirst(' mm', ' ${AppLocalizations.of(context).mm}'),
                    style: t.bodySmall,
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
