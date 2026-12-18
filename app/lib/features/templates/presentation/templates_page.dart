import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:sls_layout/sls_layout.dart';

import '../../../app/router.dart';
import '../../../designsystem/surfaces.dart';
import '../../../designsystem/tokens.dart';
import '../../../shared/l10n/gen/app_localizations.dart';
import '../../home/presentation/home_actions.dart';
import 'template_card.dart';
import '../../smart/presentation/help_button.dart';
import '../../smart/presentation/my_templates.dart';

/// Built-in template catalog filtered by category.
class TemplatesPage extends ConsumerStatefulWidget {
  const TemplatesPage({super.key});
  @override
  ConsumerState<TemplatesPage> createState() => _TemplatesPageState();
}

class _TemplatesPageState extends ConsumerState<TemplatesPage> {
  static const _mine = '_mine';
  String? _category;

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    final ar = Localizations.localeOf(context).languageCode == 'ar';
    final list = _category == null || _category == _mine
        ? TemplateCatalog.all
        : TemplateCatalog.inCategory(_category!);
    final actions = HomeActions(context, ref);
    return Scaffold(
      body: SafeArea(
        bottom: false,
        child: Column(
          children: [
            PageHeader(
              title: l.templates,
              subtitle: l.templatesCount(TemplateCatalog.all.length),
              actions: [
                const HelpButton(screen: 'templates'),
                IconButton(
                  key: const Key('open-gallery'),
                  tooltip: l.galleryOpen,
                  icon: const Icon(Icons.collections_bookmark_outlined),
                  onPressed: () => context.go(Routes.gallery),
                ),
                IconButton(
                  key: const Key('import-slabel'),
                  tooltip: l.importSlabel,
                  icon: const Icon(Icons.file_open_outlined),
                  onPressed: actions.importSlabel,
                ),
              ],
            ),
            SizedBox(
              height: 52,
              child: ListView(
                scrollDirection: Axis.horizontal,
                padding: const EdgeInsets.symmetric(horizontal: SlsSpace.xl, vertical: SlsSpace.sm),
                children: [
                  ChoiceChip(
                    key: const Key('cat-mine'),
                    avatar: const Icon(Icons.bookmark_rounded, size: 18),
                    label: Text(l.myTemplates),
                    selected: _category == _mine,
                    onSelected: (_) => setState(() => _category = _mine),
                  ),
                  const SizedBox(width: SlsSpace.sm),
                  ChoiceChip(
                    label: Text(l.allCategories),
                    selected: _category == null,
                    onSelected: (_) => setState(() => _category = null),
                  ),
                  for (final c in TemplateCatalog.categories)
                    Padding(
                      padding: const EdgeInsetsDirectional.only(start: SlsSpace.sm),
                      child: ChoiceChip(
                        key: ValueKey('cat-${c.key}'),
                        label: Text(ar ? c.nameAr : c.nameEn),
                        selected: _category == c.key,
                        onSelected: (_) => setState(() => _category = c.key),
                      ),
                    ),
                ],
              ),
            ),
            if (_category == _mine)
              const Expanded(child: MyTemplatesGrid())
            else
              Expanded(
                child: GridView.builder(
                  padding: const EdgeInsets.fromLTRB(SlsSpace.xl, SlsSpace.md, SlsSpace.xl, 120),
                  gridDelegate: const SliverGridDelegateWithMaxCrossAxisExtent(
                    maxCrossAxisExtent: 240,
                    mainAxisExtent: 200,
                    crossAxisSpacing: SlsSpace.md,
                    mainAxisSpacing: SlsSpace.md,
                  ),
                  itemCount: list.length,
                  itemBuilder: (_, i) =>
                      TemplateCard(template: list[i], onTap: () => actions.fromTemplate(list[i])),
                ),
              ),
          ],
        ),
      ),
    );
  }
}
