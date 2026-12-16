import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:sls_layout/sls_layout.dart';

import '../../../designsystem/tokens.dart';
import '../../../shared/l10n/gen/app_localizations.dart';
import '../../home/presentation/home_actions.dart';
import 'template_card.dart';

/// Built-in template catalog filtered by category.
class TemplatesPage extends ConsumerStatefulWidget {
  const TemplatesPage({super.key});
  @override
  ConsumerState<TemplatesPage> createState() => _TemplatesPageState();
}

class _TemplatesPageState extends ConsumerState<TemplatesPage> {
  String? _category;

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    final ar = Localizations.localeOf(context).languageCode == 'ar';
    final list = _category == null ? TemplateCatalog.all : TemplateCatalog.inCategory(_category!);
    final actions = HomeActions(context, ref);
    return Scaffold(
      appBar: AppBar(title: Text(l.templates)),
      body: Column(
        children: [
          SizedBox(
            height: 52,
            child: ListView(
              scrollDirection: Axis.horizontal,
              padding: const EdgeInsets.symmetric(horizontal: SlsSpace.lg, vertical: SlsSpace.sm),
              children: [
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
          Expanded(
            child: GridView.builder(
              padding: const EdgeInsets.all(SlsSpace.lg),
              gridDelegate: const SliverGridDelegateWithMaxCrossAxisExtent(
                maxCrossAxisExtent: 220,
                mainAxisExtent: 190,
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
    );
  }
}
