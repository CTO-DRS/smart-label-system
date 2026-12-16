import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../designsystem/components.dart';
import '../../../designsystem/tokens.dart';
import '../../../shared/l10n/gen/app_localizations.dart';
import '../../designs/design_service.dart';
import '../application/editor_controller.dart';
import 'canvas/canvas_view_controller.dart';
import 'canvas/editor_canvas.dart';
import 'panels/inspector_panel.dart';
import 'panels/layers_panel.dart';
import 'shortcuts.dart';
import 'toolbar/add_element_bar.dart';
import 'toolbar/autosave_indicator.dart';
import 'toolbar/contextual_toolbar.dart';

/// Full-screen label editor. Wide screens: layers | canvas | inspector.
/// Narrow screens: canvas with layers/inspector in bottom sheets.
class EditorPage extends ConsumerStatefulWidget {
  const EditorPage({super.key, required this.designId});
  final String designId;

  @override
  ConsumerState<EditorPage> createState() => _EditorPageState();
}

class _EditorPageState extends ConsumerState<EditorPage> with WidgetsBindingObserver {
  final _view = CanvasViewController();
  final _focus = FocusNode(debugLabel: 'editor');

  EditorController get _ctrl => ref.read(editorControllerProvider(widget.designId).notifier);

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (state == AppLifecycleState.paused || state == AppLifecycleState.inactive) {
      _ctrl.flush();
    }
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    _view.dispose();
    _focus.dispose();
    super.dispose();
  }

  Future<void> _export() async {
    final l = AppLocalizations.of(context);
    final messenger = ScaffoldMessenger.of(context);
    try {
      await _ctrl.flush();
      final f = await ref.read(designServiceProvider).exportSlabel(widget.designId);
      messenger.showSnackBar(SnackBar(content: Text(l.exportedTo(f.path))));
    } catch (e) {
      messenger.showSnackBar(SnackBar(content: Text(l.operationFailed('$e'))));
    }
  }

  void _sheet(Widget child) => showModalBottomSheet<void>(
    context: context,
    isScrollControlled: true,
    showDragHandle: true,
    builder: (_) => SizedBox(height: MediaQuery.sizeOf(context).height * 0.6, child: child),
  );

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    final s = ref.watch(editorControllerProvider(widget.designId));
    final wide = MediaQuery.sizeOf(context).width >= SlsBreakpoints.wide;
    final doc = s.document;
    return Scaffold(
      appBar: AppBar(
        leading: IconButton(
          icon: const BackButtonIcon(),
          onPressed: () async {
            await _ctrl.flush();
            if (context.mounted) context.go('/');
          },
        ),
        title: Text(doc?.name ?? l.editor, overflow: TextOverflow.ellipsis),
        actions: doc == null
            ? null
            : [
                AutosaveIndicator(status: _ctrl.autosave.status),
                IconButton(
                  key: const Key('print'),
                  tooltip: l.print,
                  icon: const Icon(Icons.print_outlined),
                  onPressed: () async {
                    await _ctrl.flush();
                    if (context.mounted) context.go('/print/${widget.designId}');
                  },
                ),
                IconButton(
                  key: const Key('undo'),
                  tooltip: l.undo,
                  icon: const Icon(Icons.undo),
                  onPressed: s.canUndo ? _ctrl.undo : null,
                ),
                IconButton(
                  key: const Key('redo'),
                  tooltip: l.redo,
                  icon: const Icon(Icons.redo),
                  onPressed: s.canRedo ? _ctrl.redo : null,
                ),
                IconButton(
                  tooltip: l.grid,
                  isSelected: s.showGrid,
                  icon: const Icon(Icons.grid_4x4),
                  onPressed: _ctrl.toggleGrid,
                ),
                IconButton(
                  tooltip: l.snap,
                  isSelected: s.snap.guidesEnabled,
                  icon: const Icon(Icons.straighten),
                  onPressed: _ctrl.toggleSnap,
                ),
                if (wide) ...[
                  IconButton(
                    tooltip: l.zoomOut,
                    icon: const Icon(Icons.zoom_out),
                    onPressed: () => _view.zoomBy(0.8),
                  ),
                  IconButton(
                    tooltip: l.zoomFit,
                    icon: const Icon(Icons.fit_screen),
                    onPressed: _view.fit,
                  ),
                  IconButton(
                    tooltip: l.zoomIn,
                    icon: const Icon(Icons.zoom_in),
                    onPressed: () => _view.zoomBy(1.25),
                  ),
                ],
                PopupMenuButton<String>(
                  onSelected: (v) {
                    if (v == 'export') _export();
                    if (v == 'fit') _view.fit();
                  },
                  itemBuilder: (_) => [
                    PopupMenuItem(value: 'export', child: Text(l.exportSlabel)),
                    if (!wide) PopupMenuItem(value: 'fit', child: Text(l.zoomFit)),
                  ],
                ),
              ],
      ),
      body: switch (s) {
        _ when s.error != null => EmptyState(icon: Icons.error_outline, message: l.designNotFound),
        _ when s.loading => const Center(child: CircularProgressIndicator()),
        _ => EditorShortcuts(
          ctrl: _ctrl,
          view: _view,
          focusNode: _focus,
          child: wide ? _wideBody() : _narrowBody(l),
        ),
      },
    );
  }

  Widget _canvasArea({required bool vertical}) => Listener(
    onPointerDown: (_) => _focus.requestFocus(),
    child: Stack(
      children: [
        Positioned.fill(
          child: ColoredBox(
            color: Theme.of(context).colorScheme.surfaceContainerLowest,
            child: EditorCanvas(designId: widget.designId, view: _view),
          ),
        ),
        Positioned(
          top: SlsSpace.md,
          left: 0,
          right: 0,
          child: Center(child: ContextualToolbar(designId: widget.designId)),
        ),
        if (vertical)
          PositionedDirectional(
            start: SlsSpace.md,
            top: 0,
            bottom: 0,
            child: Center(
              child: AddElementBar(
                vertical: true,
                onAdd: (k) => _ctrl.add(k, sampleText: AppLocalizations.of(context).newText),
              ),
            ),
          )
        else
          Positioned(
            bottom: SlsSpace.md,
            left: 0,
            right: 0,
            child: Center(
              child: AddElementBar(
                onAdd: (k) => _ctrl.add(k, sampleText: AppLocalizations.of(context).newText),
              ),
            ),
          ),
      ],
    ),
  );

  Widget _wideBody() => Row(
    children: [
      SizedBox(width: 240, child: LayersPanel(designId: widget.designId)),
      const VerticalDivider(width: 1),
      Expanded(child: _canvasArea(vertical: true)),
      const VerticalDivider(width: 1),
      SizedBox(width: 300, child: InspectorPanel(designId: widget.designId)),
    ],
  );

  Widget _narrowBody(AppLocalizations l) => Column(
    children: [
      Expanded(child: _canvasArea(vertical: false)),
      Material(
        elevation: 2,
        child: SafeArea(
          top: false,
          child: Row(
            children: [
              Expanded(
                child: TextButton.icon(
                  icon: const Icon(Icons.layers_outlined),
                  label: Text(l.layers),
                  onPressed: () => _sheet(LayersPanel(designId: widget.designId)),
                ),
              ),
              Expanded(
                child: TextButton.icon(
                  icon: const Icon(Icons.tune),
                  label: Text(l.inspector),
                  onPressed: () => _sheet(InspectorPanel(designId: widget.designId)),
                ),
              ),
            ],
          ),
        ),
      ),
    ],
  );
}
