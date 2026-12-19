import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:sls_layout/sls_layout.dart';

import '../../../app/router.dart';
import '../../../data/repositories/printer_repository.dart';
import '../../../designsystem/brand.dart';
import '../../../designsystem/tokens.dart';
import '../../../shared/l10n/gen/app_localizations.dart';
import '../../printing/application/printing_providers.dart';
import 'home_actions.dart';

/// Bento grid of the main actions. Two columns on phones, three on wide
/// screens; the printer tile spans the full width and shows its state.
class HomeBento extends ConsumerWidget {
  const HomeBento({
    super.key,
    required this.actions,
    this.lastDesignId,
    this.printed = false,
    this.onPalette,
  });
  final HomeActions actions;

  /// The last printed design (or, before any print, the last edited one).
  final String? lastDesignId;
  final bool printed;
  final VoidCallback? onPalette;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l = AppLocalizations.of(context);
    final printers = ref.watch(printersProvider).value ?? const <PrinterSetup>[];
    final tiles = [
      _Tile(
        key: const Key('qa-new'),
        icon: Icons.crop_landscape_rounded,
        title: l.newBlankLabel,
        subtitle: l.newLabelSub,
        onTap: actions.newBlank,
      ),
      _Tile(
        key: const Key('qa-template'),
        icon: Icons.auto_awesome_mosaic_rounded,
        title: l.fromTemplate,
        subtitle: l.templatesCount(TemplateCatalog.all.length),
        onTap: () => context.go(Routes.templates),
      ),
      _Tile(
        key: const Key('qa-import'),
        icon: Icons.table_chart_rounded,
        title: l.importData,
        subtitle: l.importDataSub,
        onTap: () => context.go(Routes.data),
      ),
      _Tile(
        key: const Key('qa-print-last'),
        icon: Icons.print_rounded,
        title: l.printLastLabel,
        subtitle: lastDesignId == null ? l.noLastDesign : (printed ? l.lastPrinted : l.lastDesign),
        onTap: lastDesignId == null ? null : () => context.push('/print/$lastDesignId'),
      ),
      _Tile(
        key: const Key('qa-library'),
        icon: Icons.inventory_2_rounded,
        title: l.productLibrary,
        subtitle: l.librarySub,
        onTap: () => context.go(Routes.library),
      ),
      _Tile(
        key: const Key('qa-palette'),
        icon: Icons.manage_search_rounded,
        title: l.paletteTitle,
        subtitle: l.paletteSub,
        onTap: onPalette,
      ),
    ];
    final printerTile = _PrinterTile(printers: printers);
    return LayoutBuilder(
      builder: (_, box) {
        final cols = box.maxWidth >= 720 ? 3 : 2;
        const gap = SlsSpace.md;
        final w = (box.maxWidth - gap * (cols - 1)) / cols;
        return Wrap(
          spacing: gap,
          runSpacing: gap,
          children: [
            for (final t in tiles) SizedBox(width: w, height: 128, child: t),
            SizedBox(width: box.maxWidth, child: printerTile),
          ],
        );
      },
    );
  }
}

class _Tile extends StatelessWidget {
  const _Tile({
    super.key,
    required this.icon,
    required this.title,
    required this.subtitle,
    required this.onTap,
  });
  final IconData icon;
  final String title, subtitle;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final c = Theme.of(context).colorScheme;
    final t = Theme.of(context).textTheme;
    final enabled = onTap != null;
    return PressableScale(
      onTap: onTap,
      semanticLabel: title,
      child: AnimatedOpacity(
        opacity: enabled ? 1 : 0.55,
        duration: SlsMotion.of(context).fast,
        child: Container(
          padding: const EdgeInsets.all(SlsSpace.lg),
          decoration: BoxDecoration(
            color: c.surfaceContainerLow,
            borderRadius: BorderRadius.circular(SlsRadius.lg),
            border: Border.all(color: c.outlineVariant),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // At large text sizes the tile keeps its size and drops the
              // decorative icon so the words fit (accessibility, ADR 0019).
              if (MediaQuery.textScalerOf(context).scale(10) <= 15)
                Container(
                  width: 40,
                  height: 40,
                  decoration: BoxDecoration(
                    color: c.primary.withValues(alpha: 0.14),
                    borderRadius: BorderRadius.circular(SlsRadius.sm),
                  ),
                  child: Icon(icon, color: c.primary, size: 22),
                ),
              const Spacer(),
              Text(title, style: t.titleMedium, maxLines: 1, overflow: TextOverflow.ellipsis),
              Text(subtitle, style: t.bodySmall, maxLines: 1, overflow: TextOverflow.ellipsis),
            ],
          ),
        ),
      ),
    );
  }
}

class _PrinterTile extends StatelessWidget {
  const _PrinterTile({required this.printers});
  final List<PrinterSetup> printers;

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    final c = Theme.of(context).colorScheme;
    final t = Theme.of(context).textTheme;
    final def = printers.where((p) => p.isDefault).firstOrNull ?? printers.firstOrNull;
    final ok = def != null;
    final dot = ok ? SlsColors.amber : c.outline;
    return PressableScale(
      key: const Key('qa-printers'),
      semanticLabel: l.printers,
      onTap: () => context.go(ok ? Routes.printers : '/printers/edit/new'),
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: SlsSpace.lg, vertical: SlsSpace.md),
        decoration: BoxDecoration(
          color: c.surfaceContainerLow,
          borderRadius: BorderRadius.circular(SlsRadius.lg),
          border: Border.all(color: c.outlineVariant),
        ),
        child: Row(
          children: [
            Icon(
              ok ? Icons.print_rounded : Icons.print_disabled_outlined,
              color: c.onSurfaceVariant,
            ),
            const SizedBox(width: SlsSpace.md),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    ok ? def.info.displayName : l.printersNone,
                    style: t.titleSmall,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                  ),
                  Text(ok ? l.printersCount(printers.length) : l.addPrinter, style: t.bodySmall),
                ],
              ),
            ),
            Flexible(
              child: Container(
                padding: const EdgeInsets.symmetric(horizontal: SlsSpace.sm, vertical: SlsSpace.xs),
                decoration: BoxDecoration(
                  color: dot.withValues(alpha: 0.14),
                  borderRadius: BorderRadius.circular(SlsRadius.pill),
                ),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Container(
                      width: 8,
                      height: 8,
                      decoration: BoxDecoration(color: dot, shape: BoxShape.circle),
                    ),
                    const SizedBox(width: SlsSpace.xs),
                    Flexible(
                      child: Text(
                        ok ? l.printerUnverified : l.printersNone,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: t.labelSmall?.copyWith(color: c.onSurface),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
