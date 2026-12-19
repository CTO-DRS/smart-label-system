import 'package:flutter/gestures.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:sls_assistant/sls_assistant.dart';

import '../../../app/popup_watch.dart';
import '../../../app/router.dart';
import '../../../designsystem/tokens.dart';
import '../../../shared/l10n/gen/app_localizations.dart';
import '../application/smart_providers.dart';

/// Which coach-mark screen a route belongs to.
String? coachScreenFor(String path) => switch (path) {
  _ when path.startsWith('/editor/') => 'editor',
  '/printers' => 'printers',
  _ when path.startsWith('/batch/') => 'batch',
  _ => null,
};

/// Router-level overlay for coach marks. It follows the router location,
/// finds each step's target by its `Key`, and shows a small card that
/// never blocks the page: «أرني» outlines the target, «نفّذها عني» taps it.
/// It sits above the navigator, so it hides itself while a bottom sheet,
/// dialog or menu is open and comes back when that closes.
class CoachLayer extends ConsumerStatefulWidget {
  const CoachLayer({super.key, required this.router, required this.child});
  final GoRouter router;
  final Widget child;
  @override
  ConsumerState<CoachLayer> createState() => _CoachLayerState();
}

class _CoachLayerState extends ConsumerState<CoachLayer> {
  final _content = GlobalKey();
  final _stack = GlobalKey();
  String? _screen;
  int _i = 0;
  Rect? _highlight;
  bool _found = false;
  late final PopupWatch _popups;

  void _onPopups() {
    if (mounted) setState(() {});
  }

  @override
  void initState() {
    super.initState();
    widget.router.routerDelegate.addListener(_onRoute);
    _popups = ref.read(popupWatchProvider)..addListener(_onPopups);
    WidgetsBinding.instance.addPostFrameCallback((_) => _onRoute());
  }

  @override
  void dispose() {
    widget.router.routerDelegate.removeListener(_onRoute);
    _popups.removeListener(_onPopups);
    super.dispose();
  }

  void _onRoute() {
    final path = widget.router.routerDelegate.currentConfiguration.uri.path;
    final s = coachScreenFor(path);
    if (s == _screen) return;
    setState(() {
      _screen = s;
      _i = 0;
      _highlight = null;
      _found = false;
    });
    _probe();
  }

  /// Re-checks after a few frames that the current step's target exists.
  void _probe([int tries = 8]) {
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;
      final ok = _steps.length > _i && _find(_steps[_i].target) != null;
      if (ok != _found) setState(() => _found = ok);
      if (!ok && tries > 0) {
        Future<void>.delayed(const Duration(milliseconds: 120), () => _probe(tries - 1));
      }
    });
  }

  List<CoachStep> get _steps {
    final engine = ref.read(guidanceEngineProvider).value;
    final memory = ref.read(guidanceMemoryProvider).value;
    if (_screen == null || engine == null || memory == null) return const [];
    return engine.coachFor(_screen!, memory);
  }

  Element? _find(String target) {
    final key = ValueKey<String>(target);
    Element? hit;
    void visit(Element e) {
      if (e.widget.key == key && e.renderObject is RenderBox) {
        final b = e.renderObject! as RenderBox;
        if (b.attached && b.hasSize) hit = e;
      }
      e.visitChildren(visit);
    }

    _content.currentContext?.visitChildElements(visit);
    return hit;
  }

  Rect? _rectOf(Element e) {
    final box = e.renderObject! as RenderBox;
    final stack = _stack.currentContext?.findRenderObject() as RenderBox?;
    if (stack == null) return null;
    return box.localToGlobal(Offset.zero, ancestor: stack) & box.size;
  }

  void _showMe(CoachStep s) {
    final e = _find(s.target);
    if (e == null) return;
    setState(() => _highlight = _rectOf(e));
  }

  void _doIt(CoachStep s) {
    final e = _find(s.target);
    if (e == null) return;
    final box = e.renderObject! as RenderBox;
    final c = box.localToGlobal(box.size.center(Offset.zero));
    _advance();
    const pointer = 0x5c0ac4;
    GestureBinding.instance
      ..handlePointerEvent(PointerDownEvent(pointer: pointer, position: c))
      ..handlePointerEvent(PointerUpEvent(pointer: pointer, position: c));
  }

  void _advance() {
    setState(() {
      _i++;
      _highlight = null;
      _found = false;
    });
    _probe();
  }

  void _close(List<CoachStep> steps) {
    final mem = ref.read(guidanceMemoryProvider.notifier);
    for (final s in steps) {
      mem.dismiss('coach:${s.id}');
    }
    setState(() => _highlight = null);
  }

  @override
  Widget build(BuildContext context) {
    ref.watch(guidanceMemoryProvider);
    ref.watch(guidanceEngineProvider);
    final steps = _steps;
    final step = _found && _i < steps.length && !_popups.isOpen ? steps[_i] : null;
    return Stack(
      key: _stack,
      children: [
        KeyedSubtree(key: _content, child: widget.child),
        if (_highlight != null && step != null)
          Positioned.fromRect(
            rect: _highlight!.inflate(4),
            child: IgnorePointer(
              child: DecoratedBox(
                key: const Key('coach-highlight'),
                decoration: BoxDecoration(
                  border: Border.all(color: SlsColors.lime, width: 3),
                  borderRadius: BorderRadius.circular(SlsRadius.md),
                ),
              ),
            ),
          ),
        if (step != null)
          PositionedDirectional(
            start: SlsSpace.lg,
            end: SlsSpace.lg,
            bottom: SlsSpace.lg,
            child: SafeArea(
              child: Align(
                alignment: AlignmentDirectional.bottomStart,
                child: ConstrainedBox(
                  constraints: const BoxConstraints(maxWidth: 420),
                  child: _CoachCard(
                    step: step,
                    index: _i,
                    count: steps.length,
                    onShow: () => _showMe(step),
                    onDo: step.doAction == null ? null : () => _doIt(step),
                    onNext: _advance,
                    onClose: () => _close(steps),
                  ),
                ),
              ),
            ),
          ),
      ],
    );
  }
}

class _CoachCard extends StatelessWidget {
  const _CoachCard({
    required this.step,
    required this.index,
    required this.count,
    required this.onShow,
    required this.onDo,
    required this.onNext,
    required this.onClose,
  });
  final CoachStep step;
  final int index, count;
  final VoidCallback onShow, onNext, onClose;
  final VoidCallback? onDo;

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    final lang = Localizations.localeOf(context).languageCode;
    final t = Theme.of(context).textTheme;
    return Material(
      key: Key('coach-${step.id}'),
      elevation: 6,
      color: SlsColors.ink,
      borderRadius: BorderRadius.circular(SlsRadius.lg),
      child: Padding(
        padding: const EdgeInsets.fromLTRB(SlsSpace.lg, SlsSpace.sm, SlsSpace.xs, SlsSpace.sm),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Expanded(
                  child: Text(
                    step.title.of(lang),
                    style: t.titleSmall?.copyWith(color: Colors.white),
                  ),
                ),
                Text('${index + 1}/$count', style: t.labelSmall?.copyWith(color: Colors.white70)),
                // No tooltip (this layer sits above the Navigator's Overlay),
                // so the screen-reader name comes from Semantics.
                MergeSemantics(
                  child: Semantics(
                    label: AppLocalizations.of(context).dismissTip,
                    child: IconButton(
                      key: const Key('coach-close'),
                      color: Colors.white70,
                      icon: const Icon(Icons.close_rounded, size: 18),
                      onPressed: onClose,
                    ),
                  ),
                ),
              ],
            ),
            Text(step.body.of(lang), style: t.bodySmall?.copyWith(color: const Color(0xFFD5DCE5))),
            Wrap(
              spacing: SlsSpace.xs,
              children: [
                TextButton(
                  key: const Key('coach-show'),
                  style: TextButton.styleFrom(foregroundColor: SlsColors.lime),
                  onPressed: onShow,
                  child: Text(l.coachShowMe),
                ),
                if (onDo != null)
                  TextButton(
                    key: const Key('coach-do'),
                    style: TextButton.styleFrom(foregroundColor: SlsColors.lime),
                    onPressed: onDo,
                    child: Text(l.coachDoIt),
                  ),
                TextButton(
                  key: const Key('coach-next'),
                  style: TextButton.styleFrom(foregroundColor: Colors.white),
                  onPressed: onNext,
                  child: Text(l.coachNext),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}
