import 'package:flutter/material.dart';

import 'tokens.dart';

/// Section title with optional trailing action.
class SectionHeader extends StatelessWidget {
  const SectionHeader(this.title, {super.key, this.action});
  final String title;
  final Widget? action;

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.only(bottom: SlsSpace.sm),
    child: Row(
      children: [
        Expanded(
          child: Text(
            title,
            style: Theme.of(context).textTheme.titleMedium?.copyWith(fontWeight: FontWeight.w600),
          ),
        ),
        ?action,
      ],
    ),
  );
}

/// Centered icon + message for empty lists.
class EmptyState extends StatelessWidget {
  const EmptyState({super.key, required this.icon, required this.message, this.action});
  final IconData icon;
  final String message;
  final Widget? action;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return Padding(
      padding: const EdgeInsets.all(SlsSpace.xl),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, size: 40, color: scheme.outline),
          const SizedBox(height: SlsSpace.sm),
          Text(
            message,
            textAlign: TextAlign.center,
            style: TextStyle(color: scheme.onSurfaceVariant),
          ),
          if (action != null) ...[const SizedBox(height: SlsSpace.md), action!],
        ],
      ),
    );
  }
}

/// Small rectangle preview of a label's aspect ratio.
class LabelSizeGlyph extends StatelessWidget {
  const LabelSizeGlyph({super.key, required this.width, required this.height, this.box = 40});
  final int width;
  final int height;
  final double box;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final ratio = width / height;
    final w = ratio >= 1 ? box : box * ratio;
    final h = ratio >= 1 ? box / ratio : box;
    return SizedBox(
      width: box,
      height: box,
      child: Center(
        child: Container(
          width: w,
          height: h,
          decoration: BoxDecoration(
            color: SlsColors.canvasPaper,
            borderRadius: BorderRadius.circular(3),
            border: Border.all(color: scheme.outline),
          ),
        ),
      ),
    );
  }
}
