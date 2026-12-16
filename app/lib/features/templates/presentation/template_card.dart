import 'package:flutter/material.dart';
import 'package:sls_layout/sls_layout.dart';

import '../../../designsystem/tokens.dart';
import '../../editor/presentation/canvas/label_painter.dart';
import '../../editor/presentation/canvas/view_transform.dart';

/// Card with a live miniature of the template (drawn by the same painter as
/// the editor, so the preview is not a static picture).
class TemplateCard extends StatelessWidget {
  const TemplateCard({super.key, required this.template, required this.onTap});
  final LabelTemplate template;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final ar = Localizations.localeOf(context).languageCode == 'ar';
    final doc = template.instantiate(id: 'preview');
    return Card(
      key: ValueKey('tpl-${template.id}'),
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: onTap,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Expanded(
              child: ColoredBox(
                color: Theme.of(context).colorScheme.surfaceContainerHighest.withValues(alpha: 0.4),
                child: LayoutBuilder(
                  builder: (_, box) => CustomPaint(
                    painter: LabelPainter(
                      document: doc,
                      view: ViewTransform.fit(
                        doc.canvas.width,
                        doc.canvas.height,
                        box.biggest,
                        padding: 10,
                      ),
                      showGrid: false,
                      gridSize: 100,
                      guides: const [],
                      dark: false,
                    ),
                  ),
                ),
              ),
            ),
            Padding(
              padding: const EdgeInsets.all(SlsSpace.sm),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    ar ? template.nameAr : template.nameEn,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: const TextStyle(fontWeight: FontWeight.w600),
                  ),
                  Text(template.sizeLabel, style: Theme.of(context).textTheme.bodySmall),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
