import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../designsystem/components.dart';
import '../../../designsystem/tokens.dart';
import '../../../shared/files/file_access.dart';
import '../../../shared/l10n/gen/app_localizations.dart';
import '../../assistant/presentation/review_panel.dart';
import '../../designs/design_service.dart';
import '../application/editor_controller.dart';
import 'package:sls_core/sls_core.dart';

import 'canvas/canvas_view_controller.dart';
import 'editor_actions.dart';
import 'canvas/inline_text_editor.dart';
import 'canvas/canvas_area.dart';
import 'panels/inspector_panel.dart';
import 'panels/layers_panel.dart';
import 'panels/side_panel.dart';
import 'shortcuts.dart';
import 'toolbar/autosave_indicator.dart';
import '../../smart/presentation/editor_tips.dart';
import '../../smart/presentation/help_button.dart';

/// Full-screen label editor. Wide screens: layers | canvas | inspector.
/// Narrow screens: canvas with layers/inspector in bottom sheets.
class EditorPage extends ConsumerStatefulWidget {
  const EditorPage({super.key, required this.designId, this.openReview = false});
  final String designId;

  /// Opens the assistant's review once the design is loaded (after the
  /// assistant generated it).
  final bool openReview;

  @override
  ConsumerState<EditorPage> createState() => _EditorPageState();
}

class _EditorPageState extends ConsumerState<EditorPage> with WidgetsBindingObserver {
  final _view = CanvasViewController();
  final _focus = FocusNode(debugLabel: 'editor');
  late SidePanelTab _tab = widget.openReview ? SidePanelTab.review : SidePanelTab.properties;
  bool _rulers = true;
  bool _reviewShown = false;

  EditorController get _ctrl => ref.read(editorControllerProvider(widget.designId).notifier);
  EditorActions get _act => EditorActions(context, ref, widget.designId);
  StreamSubscription<int>? _deletes;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
    _deletes = _act.listenDeletes();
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
    _deletes?.cancel();
    _view.dispose();
    _focus.dispose();
    super.dispose();
  }

  Future<void> _export() async {
    final l = AppLocalizations.of(context);
    final messenger = ScaffoldMessenger.of(context);
    try {
      await _ctrl.flush();
      final e = await ref.read(designServiceProvider).encodeSlabel(widget.designId);
      final saved = await ref
          .read(fileAccessProvider)
          .save(
            suggestedName: e.name,
            label: l.slabelFiles,
            extensions: const ['slabel'],
            bytes: e.bytes,
            folder: 'exports',
          );
      if (saved != null) messenger.showSnackBar(SnackBar(content: Text(l.exportedTo(saved.path))));
    } catch (e) {
      messenger.showSnackBar(SnackBar(content: Text(l.operationFailed('$e'))));
    }
  }

  /// Opens the in-place editor when exactly one unlocked text is selected.
  void _editSelectedText() {
    final sel = ref.read(editorControllerProvider(widget.designId)).editor?.selectedElements;
    if (sel == null || sel.length != 1) return;
    final e = sel.single;
    if (e is TextElement && !e.locked) {
      ref.read(inlineEditProvider(widget.designId).notifier).start(e.id);
    }
  }

  void _sheet(Widget child) => showModalBottomSheet<void>(
    context: context,
    isScrollControlled: true,
    showDragHandle: true,
    builder: (_) => SizedBox(height: MediaQuery.sizeOf(context).height * 0.6, child: child),
  );

  void _maybeOpenReviewSheet(bool wide, bool loaded) {
    if (!widget.openReview || wide || !loaded || _reviewShown) return;
    _reviewShown = true;
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) showReviewSheet(context, widget.designId);
    });
  }

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    final s = ref.watch(editorControllerProvider(widget.designId));
    final wide = MediaQuery.sizeOf(context).width >= SlsBreakpoints.wide;
    final doc = s.document;
    _maybeOpenReviewSheet(wide, doc != null);
    final issues = doc == null ? 0 : reviewOf(doc).length;
    return Scaffold(
      appBar: AppBar(
        leading: IconButton(
          icon: const BackButtonIcon(),
          tooltip: MaterialLocalizations.of(context).backButtonTooltip,
          onPressed: () async {
            await _ctrl.flush();
            if (context.mounted) context.go('/');
          },
        ),
        title: Text(doc?.name ?? l.editor, overflow: TextOverflow.ellipsis),
        actions: doc == null
            ? const [HelpButton(screen: 'editor')]
            : [
                const HelpButton(screen: 'editor'),
                AutosaveIndicator(status: _ctrl.autosave.status),
                IconButton(
                  key: const Key('review'),
                  tooltip: l.reviewDesign,
                  icon: Badge.count(
                    count: issues,
                    isLabelVisible: issues > 0,
                    child: const Icon(Icons.auto_awesome_outlined),
                  ),
                  onPressed: () => wide
                      ? setState(() => _tab = SidePanelTab.review)
                      : showReviewSheet(context, widget.designId),
                ),
                IconButton(
                  key: const Key('undo'),
                  tooltip: l.undo,
                  icon: const Icon(Icons.undo_rounded),
                  onPressed: s.canUndo ? _ctrl.undo : null,
                ),
                IconButton(
                  key: const Key('redo'),
                  tooltip: l.redo,
                  icon: const Icon(Icons.redo_rounded),
                  onPressed: s.canRedo ? _ctrl.redo : null,
                ),
                IconButton(
                  key: const Key('print'),
                  tooltip: l.print,
                  icon: const Icon(Icons.print_rounded),
                  onPressed: _act.print,
                ),
                PopupMenuButton<String>(
                  key: const Key('editor-menu'),
                  onSelected: (v) {
                    if (v == 'export') _export();
                    if (v == 'batch') context.go('/batch/${widget.designId}');
                    if (v == 'fill') _act.fillWithProduct();
                    if (v == 'thermal') _act.print(thermal: true);
                  },
                  itemBuilder: (_) => [
                    PopupMenuItem(value: 'fill', child: Text(l.fillFromProduct)),
                    PopupMenuItem(value: 'batch', child: Text(l.batchPrint)),
                    PopupMenuItem(
                      key: const Key('menu-thermal'),
                      value: 'thermal',
                      child: Text(l.thermalPreview),
                    ),
                    PopupMenuItem(value: 'export', child: Text(l.exportSlabel)),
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
          onEditText: _editSelectedText,
          onSave: _act.saveNow,
          onPrint: _act.print,
          child: Column(
            children: [
              if (doc != null) EditorTips(document: doc, onReplace: _ctrl.replaceDocument),
              Expanded(child: wide ? _wideBody() : _narrowBody(l)),
            ],
          ),
        ),
      },
    );
  }

  Widget _canvasArea({required bool wide}) => Listener(
    onPointerDown: (_) => _focus.requestFocus(),
    child: CanvasArea(
      designId: widget.designId,
      view: _view,
      wide: wide,
      showRulers: _rulers,
      onToggleRulers: () => setState(() => _rulers = !_rulers),
    ),
  );

  Widget _wideBody() => Row(
    children: [
      SizedBox(width: 240, child: LayersPanel(designId: widget.designId)),
      const VerticalDivider(width: 1),
      Expanded(child: _canvasArea(wide: true)),
      const VerticalDivider(width: 1),
      SizedBox(
        width: 320,
        child: EditorSidePanel(
          designId: widget.designId,
          tab: _tab,
          onTab: (t) => setState(() => _tab = t),
        ),
      ),
    ],
  );

  Widget _narrowBody(AppLocalizations l) => Column(
    children: [
      Expanded(child: _canvasArea(wide: false)),
      Material(
        color: Theme.of(context).colorScheme.surfaceContainerLow,
        child: SafeArea(
          top: false,
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: SlsSpace.sm, vertical: SlsSpace.xs),
            child: Row(
              children: [
                for (final (key, icon, text, Widget panel) in [
                  (
                    'sheet-layers',
                    Icons.layers_outlined,
                    l.layers,
                    LayersPanel(designId: widget.designId),
                  ),
                  (
                    'sheet-properties',
                    Icons.tune_rounded,
                    l.properties,
                    InspectorPanel(designId: widget.designId),
                  ),
                ])
                  Expanded(
                    child: TextButton.icon(
                      key: Key(key),
                      icon: Icon(icon),
                      label: Text(text),
                      onPressed: () => _sheet(panel),
                    ),
                  ),
                Expanded(
                  child: TextButton.icon(
                    key: const Key('sheet-review'),
                    icon: const Icon(Icons.auto_awesome_outlined),
                    label: Text(l.review),
                    onPressed: () => showReviewSheet(context, widget.designId),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    ],
  );
}
