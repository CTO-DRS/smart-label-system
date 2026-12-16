import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../core/theme/tokens.dart';

/// The app icon as a small mark (bundled PNG rendered from the SVG source).
class BrandMark extends StatelessWidget {
  const BrandMark({super.key, this.size = 36});
  final double size;
  @override
  Widget build(BuildContext context) => ClipRRect(
    borderRadius: BorderRadius.circular(size * 0.22),
    child: Image.asset(
      'assets/branding/icon.png',
      width: size,
      height: size,
      semanticLabel: 'Smart Label',
    ),
  );
}

/// Light selection haptic (no-op where unsupported, e.g. Windows).
void tapHaptic() => HapticFeedback.selectionClick();

/// Scales its child down slightly while pressed — the one micro-interaction
/// used on every tappable tile. Disabled when the user reduces motion.
class PressableScale extends StatefulWidget {
  const PressableScale({super.key, required this.child, required this.onTap, this.semanticLabel});
  final Widget child;
  final VoidCallback? onTap;
  final String? semanticLabel;

  @override
  State<PressableScale> createState() => _PressableScaleState();
}

class _PressableScaleState extends State<PressableScale> {
  bool _down = false;

  @override
  Widget build(BuildContext context) {
    final m = SlsMotion.of(context);
    return Semantics(
      button: true,
      label: widget.semanticLabel,
      child: GestureDetector(
        behavior: HitTestBehavior.opaque,
        onTapDown: (_) => setState(() => _down = true),
        onTapCancel: () => setState(() => _down = false),
        onTapUp: (_) => setState(() => _down = false),
        onTap: widget.onTap == null
            ? null
            : () {
                tapHaptic();
                widget.onTap!();
              },
        child: AnimatedScale(
          scale: _down && !m.reduced ? 0.97 : 1,
          duration: m.fast,
          curve: SlsCurves.standard,
          child: widget.child,
        ),
      ),
    );
  }
}

/// Accent-gradient filled surface (the one "electric" element per screen).
class AccentSurface extends StatelessWidget {
  const AccentSurface({super.key, required this.child, this.radius = SlsRadius.lg, this.padding});
  final Widget child;
  final double radius;
  final EdgeInsetsGeometry? padding;
  @override
  Widget build(BuildContext context) => DecoratedBox(
    decoration: BoxDecoration(
      gradient: SlsGradients.accent,
      borderRadius: BorderRadius.circular(radius),
      boxShadow: [
        BoxShadow(
          color: SlsColors.teal.withValues(alpha: 0.28),
          blurRadius: 18,
          offset: const Offset(0, 8),
        ),
      ],
    ),
    child: Padding(padding: padding ?? EdgeInsets.zero, child: child),
  );
}

/// Pulsing placeholder used while content loads.
class Skeleton extends StatefulWidget {
  const Skeleton({super.key, this.width, this.height = 16, this.radius = SlsRadius.sm});
  final double? width;
  final double height;
  final double radius;
  @override
  State<Skeleton> createState() => _SkeletonState();
}

class _SkeletonState extends State<Skeleton> with SingleTickerProviderStateMixin {
  late final AnimationController _c = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 900),
  );

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (SlsMotion.of(context).reduced) {
      _c.stop();
    } else if (!_c.isAnimating) {
      _c.repeat(reverse: true);
    }
  }

  @override
  void dispose() {
    _c.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final base = Theme.of(context).colorScheme.surfaceContainerHighest;
    return FadeTransition(
      opacity: Tween(begin: 0.45, end: 1.0).animate(_c),
      child: Container(
        width: widget.width,
        height: widget.height,
        decoration: BoxDecoration(color: base, borderRadius: BorderRadius.circular(widget.radius)),
      ),
    );
  }
}
