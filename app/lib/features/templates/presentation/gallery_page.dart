import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:sls_layout/sls_layout.dart';

import '../../../app/router.dart';
import '../../../designsystem/components.dart';
import '../../../designsystem/tokens.dart';
import '../../../shared/l10n/gen/app_localizations.dart';
import '../../home/presentation/home_actions.dart';
import 'template_card.dart';

/// Opens the gallery to choose a template; returns its id or null.
Future<String?> pickGalleryTemplate(BuildContext context) => Navigator.of(
  context,
).push<String>(MaterialPageRoute(builder: (_) => const GalleryPage(pick: true)));

/// «معرض القوالب» (0.5.0): the Arabic built-in gallery with search (Arabic
/// letters folded), a size filter and «ساعدني أختار» (the wizard). In
/// [pick] mode a tap returns the template id instead of opening a design.
class GalleryPage extends ConsumerStatefulWidget {
  const GalleryPage({super.key, this.pick = false});
  final bool pick;
  @override
  ConsumerState<GalleryPage> createState() => _GalleryPageState();
}

class _GalleryPageState extends ConsumerState<GalleryPage> {
  String _q = '';
  String? _size;

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    final list = TemplateGallery.search(_q, size: _size);
    final actions = HomeActions(context, ref);
    final c = Theme.of(context).colorScheme;
    return Scaffold(
      appBar: AppBar(
        title: Text(widget.pick ? l.galleryPickTitle : l.galleryTitle),
        actions: [
          if (!widget.pick)
            TextButton.icon(
              key: const Key('gallery-wizard'),
              onPressed: () => context.go(Routes.create),
              icon: const Icon(Icons.auto_awesome_rounded),
              label: Text(l.galleryWizard),
            ),
        ],
      ),
      body: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(SlsSpace.xl, SlsSpace.md, SlsSpace.xl, SlsSpace.sm),
            child: Row(
              children: [
                Expanded(
                  child: TextField(
                    key: const Key('gallery-search'),
                    onChanged: (v) => setState(() => _q = v),
                    decoration: InputDecoration(
                      hintText: l.gallerySearch,
                      prefixIcon: Icon(Icons.search_rounded, color: c.onSurfaceVariant),
                    ),
                  ),
                ),
                const SizedBox(width: SlsSpace.md),
                DropdownButton<String?>(
                  key: const Key('gallery-size'),
                  value: _size,
                  onChanged: (v) => setState(() => _size = v),
                  items: [
                    DropdownMenuItem(value: null, child: Text(l.galleryAllSizes)),
                    for (final s in TemplateGallery.sizes)
                      DropdownMenuItem(
                        value: s,
                        // Digits: keep "50×30" left-to-right in Arabic.
                        child: Text('\u2066$s\u2069 ${l.mm}'),
                      ),
                  ],
                ),
              ],
            ),
          ),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: SlsSpace.xl),
            child: Text(l.galleryCount(list.length), style: Theme.of(context).textTheme.bodySmall),
          ),
          Expanded(
            child: list.isEmpty
                ? EmptyState(icon: Icons.search_off_rounded, message: l.galleryEmpty)
                : GridView.builder(
                    padding: const EdgeInsets.fromLTRB(SlsSpace.xl, SlsSpace.md, SlsSpace.xl, 120),
                    gridDelegate: const SliverGridDelegateWithMaxCrossAxisExtent(
                      maxCrossAxisExtent: 240,
                      mainAxisExtent: 200,
                      crossAxisSpacing: SlsSpace.md,
                      mainAxisSpacing: SlsSpace.md,
                    ),
                    itemCount: list.length,
                    itemBuilder: (_, i) => TemplateCard(
                      template: list[i],
                      onTap: () => widget.pick
                          ? Navigator.of(context).pop(list[i].id)
                          : actions.fromTemplate(list[i]),
                    ),
                  ),
          ),
        ],
      ),
    );
  }
}
