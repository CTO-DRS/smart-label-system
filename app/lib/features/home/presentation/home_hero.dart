import 'package:flutter/material.dart';
import 'package:sls_core/sls_core.dart';

import '../../../designsystem/brand.dart';
import '../../../designsystem/label_preview.dart';
import '../../../designsystem/tokens.dart';
import '../../../shared/l10n/gen/app_localizations.dart';

/// "What are we printing today?" — always on ink (the signature surface in
/// both themes) with the last design coming off a paper roll.
class HomeHero extends StatelessWidget {
  const HomeHero({
    super.key,
    this.lastDesign,
    required this.onCreate,
    required this.onAssistant,
    required this.onSmart,
  });
  final LabelDocument? lastDesign;
  final VoidCallback onCreate;

  /// «+ إنشاء ذكي», the primary action (the wizard).
  final VoidCallback onSmart;
  final VoidCallback onAssistant;

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    final t = Theme.of(context).textTheme;
    final wide = MediaQuery.sizeOf(context).width >= SlsBreakpoints.medium;
    final text = Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      mainAxisSize: MainAxisSize.min,
      children: [
        Text(l.heroTitle, style: t.headlineMedium?.copyWith(color: Colors.white)),
        const SizedBox(height: SlsSpace.xs),
        Text(l.heroSubtitle, style: t.bodyMedium?.copyWith(color: const Color(0xFFB9C2CE))),
        const SizedBox(height: SlsSpace.lg),
        Wrap(
          spacing: SlsSpace.sm,
          runSpacing: SlsSpace.sm,
          children: [
            PressableScale(
              key: const Key('hero-smart'),
              semanticLabel: l.smartCreate,
              onTap: onSmart,
              child: AccentSurface(
                radius: SlsRadius.md,
                padding: const EdgeInsets.symmetric(horizontal: SlsSpace.lg, vertical: SlsSpace.md),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    const Icon(Icons.add_rounded, color: SlsColors.ink),
                    const SizedBox(width: SlsSpace.xs),
                    Text(l.smartCreate, style: t.labelLarge?.copyWith(color: SlsColors.ink)),
                  ],
                ),
              ),
            ),
            OutlinedButton.icon(
              key: const Key('hero-new'),
              onPressed: onCreate,
              style: OutlinedButton.styleFrom(
                foregroundColor: Colors.white,
                side: const BorderSide(color: Color(0x40FFFFFF)),
              ),
              icon: const Icon(Icons.crop_free_rounded),
              label: Text(l.newBlankLabel),
            ),
            OutlinedButton.icon(
              key: const Key('hero-assistant'),
              onPressed: onAssistant,
              style: OutlinedButton.styleFrom(
                foregroundColor: Colors.white,
                side: const BorderSide(color: Color(0x40FFFFFF)),
              ),
              icon: const Icon(Icons.auto_awesome_rounded, color: SlsColors.lime),
              label: Text(l.askAssistant),
            ),
          ],
        ),
      ],
    );
    final roll = PaperRollPreview(document: lastDesign, height: wide ? 190 : 150);
    return Container(
      decoration: BoxDecoration(
        gradient: SlsGradients.inkGlow,
        borderRadius: BorderRadius.circular(SlsRadius.xl),
        boxShadow: SlsElevation.high(Colors.black),
      ),
      clipBehavior: Clip.antiAlias,
      child: Stack(
        children: [
          PositionedDirectional(
            end: -60,
            top: -80,
            child: Container(
              width: 220,
              height: 220,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                gradient: RadialGradient(
                  colors: [SlsColors.teal.withValues(alpha: 0.35), Colors.transparent],
                ),
              ),
            ),
          ),
          Padding(
            padding: const EdgeInsets.all(SlsSpace.xl),
            child: wide
                ? Row(
                    children: [
                      Expanded(flex: 3, child: text),
                      const SizedBox(width: SlsSpace.lg),
                      Expanded(flex: 2, child: roll),
                    ],
                  )
                : Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      text,
                      const SizedBox(height: SlsSpace.lg),
                      roll,
                    ],
                  ),
          ),
        ],
      ),
    );
  }
}
