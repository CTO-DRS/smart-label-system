import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:sls_core/sls_core.dart';
import 'package:sls_layout/sls_layout.dart';

import '../../../app/providers.dart';
import '../../../data/autosave/autosave_controller.dart';
import '../../designs/thumbnail_service.dart';
import '../../recovery/recovery_journal.dart';
import '../domain/interaction.dart';
import 'element_factory.dart';
import 'replace_document.dart';

@immutable
class EditorViewState {
  const EditorViewState({
    this.editor,
    this.error,
    this.showGrid = true,
    this.snap = const SnapSettings(),
    this.guides = const [],
    this.canUndo = false,
    this.canRedo = false,
  });

  /// `null` while loading or when loading failed.
  final EditorState? editor;
  final Object? error;
  final bool showGrid;
  final SnapSettings snap;
  final List<Guide> guides;
  final bool canUndo;
  final bool canRedo;

  bool get loading => editor == null && error == null;
  LabelDocument? get document => editor?.document;
  Set<String> get selection => editor?.selection ?? const {};

  EditorViewState copyWith({
    EditorState? editor,
    Object? error,
    bool? showGrid,
    SnapSettings? snap,
    List<Guide>? guides,
    bool? canUndo,
    bool? canRedo,
  }) => EditorViewState(
    editor: editor ?? this.editor,
    error: error ?? this.error,
    showGrid: showGrid ?? this.showGrid,
    snap: snap ?? this.snap,
    guides: guides ?? this.guides,
    canUndo: canUndo ?? this.canUndo,
    canRedo: canRedo ?? this.canRedo,
  );
}

/// Bridges the pure [EditorEngine] to the widget tree and persists every
/// change through debounced [AutosaveController].
class EditorController extends Notifier<EditorViewState> {
  EditorController(this.designId);
  final String designId;

  EditorEngine? _engine;
  late final AutosaveController autosave;
  late final RecoveryJournal _journal;
  late final ElementFactory _factory;

  Map<String, Frame>? _dragStart;
  Frame? _dragBounds;
  int _accDx = 0, _accDy = 0;

  @override
  EditorViewState build() {
    final repo = ref.read(designRepositoryProvider);
    final thumbs = ref.read(thumbnailServiceProvider);
    _journal = ref.read(recoveryJournalProvider);
    autosave = AutosaveController((doc) async {
      final rev = await repo.save(doc);
      unawaited(_journal.saved(doc));
      if (thumbs != null) unawaited(thumbs.refresh(doc));
      return rev;
    });
    ref.onDispose(autosave.dispose);
    ref.onDispose(deletions.close);
    _load();
    return const EditorViewState();
  }

  EditorEngine get engine => _engine!;

  Future<void> _load() async {
    try {
      final doc = await ref.read(designRepositoryProvider).load(designId);
      if (doc == null) throw StateError('not found');
      _engine = EditorEngine(doc);
      _factory = ElementFactory(_engine!.ids);
      _emit();
    } catch (e) {
      state = EditorViewState(error: e);
    }
  }

  void _emit({List<Guide> guides = const []}) {
    final e = _engine;
    if (e == null) return;
    state = state.copyWith(
      editor: e.state,
      guides: guides,
      canUndo: e.history.canUndo,
      canRedo: e.history.canRedo,
    );
  }

  void _changed(bool changed, {List<Guide> guides = const []}) {
    if (changed) {
      autosave.schedule(engine.document);
      _journal.record(engine.document);
    }
    _emit(guides: guides);
  }

  // ---- commands ----
  bool run(EditorCommand c) {
    final changed = engine.execute(c);
    _changed(changed);
    return changed;
  }

  /// Applies an assistant fix (a whole new document) as one undo step.
  bool replaceDocument(LabelDocument doc) => run(ReplaceDocument(doc));

  void undo() => _changed(engine.undo());
  void redo() => _changed(engine.redo());

  void add(NewElementKind kind, {String sampleText = 'Text'}) =>
      run(AddElement(_factory.create(kind, engine.document.canvas, sampleText: sampleText)));

  /// Stores [asset] and adds an image element sized from its pixel size
  /// (aspect kept, centred). Returns the new element id.
  Future<String> addImage(LabelAsset asset, int pxWidth, int pxHeight) async {
    await ref.read(assetRepositoryProvider).put(asset);
    final id = engine.ids.next('el');
    final frame = imageFrameFor(pxWidth, pxHeight, engine.document.canvas);
    run(
      AddElement(
        ImageElement(
          ElementCommon(id: id, frame: frame),
          assetId: asset.id,
        ),
      ),
    );
    return id;
  }

  /// How many elements each delete removed (the page shows «تراجع»).
  final deletions = StreamController<int>.broadcast();

  void deleteSelection() {
    final n = engine.state.selectedElements.where((e) => !e.locked).length;
    final ok = engine.deleteSelection();
    _changed(ok);
    if (ok) deletions.add(n == 0 ? 1 : n);
  }

  void duplicateSelection() => _changed(engine.duplicateSelection());
  void groupSelection() => _changed(engine.groupSelection());
  void ungroupSelection() => _changed(engine.ungroupSelection());
  void nudge(int dx, int dy) {
    _changed(engine.nudge(dx, dy));
    engine.endGesture();
  }

  String? copySelection() => engine.copySelection();
  bool paste(String text) {
    final ok = engine.paste(text);
    _changed(ok);
    return ok;
  }

  // ---- selection (not saved) ----
  void select(Iterable<String> ids, {bool additive = false}) {
    engine.select(ids, additive: additive);
    _emit();
  }

  void toggle(String id) {
    engine.toggle(id);
    _emit();
  }

  void selectAll() {
    engine.selectAll();
    _emit();
  }

  void clearSelection() {
    engine.clearSelection();
    _emit();
  }

  /// Selects the topmost element at a document point. Returns it.
  LabelElement? selectAt(double x, double y, {bool additive = false, double tolerance = 0}) {
    final hit = hitTest(engine.document, x, y, tolerance: tolerance);
    if (hit == null) {
      if (!additive) clearSelection();
    } else if (additive) {
      toggle(hit.id);
    } else if (!engine.selection.contains(hit.id)) {
      select([hit.id]);
    }
    return hit;
  }

  // ---- move drag with snapping ----
  void beginMove() {
    final sel = engine.state.selectedElements.where((e) => !e.locked).toList();
    if (sel.isEmpty) return;
    _dragStart = {for (final e in sel) e.id: e.frame};
    _dragBounds = Frame.union(sel.map((e) => e.frame));
    _accDx = _accDy = 0;
  }

  void updateMove(double dx, double dy) {
    final start = _dragStart, bounds = _dragBounds;
    if (start == null || bounds == null) return;
    _accDx += dx.round();
    _accDy += dy.round();
    final others = [
      for (final e in engine.document.elements)
        if (!start.containsKey(e.id) && e.visible) e.frame,
    ];
    final snap = SnapEngine.snapMove(
      bounds.translate(_accDx, _accDy),
      others,
      engine.document.canvas,
      state.snap,
    );
    final tx = _accDx + snap.dx, ty = _accDy + snap.dy;
    final frames = {for (final e in start.entries) e.key: e.value.translate(tx, ty)};
    _changed(
      engine.execute(SetFrames(frames, mergeKey: 'drag', label: 'move')),
      guides: snap.guides,
    );
  }

  void endGesture() {
    _dragStart = null;
    _dragBounds = null;
    engine.endGesture();
    _emit();
  }

  // ---- resize / rotate a single element ----
  Frame? _resizeStart;

  void beginResize(String id) => _resizeStart = engine.document.elementById(id)?.frame;

  void updateResize(
    String id,
    ResizeHandle h,
    double totalDx,
    double totalDy, {
    bool keepAspect = false,
  }) {
    final start = _resizeStart;
    final el = engine.document.elementById(id);
    if (start == null || el == null) return;
    final isLine = el is LineElement;
    final f = resizeRotated(
      start,
      h,
      totalDx.round(),
      totalDy.round(),
      keepAspect: keepAspect,
      minSize: isLine ? 0 : 50,
    );
    _changed(engine.execute(SetFrames({id: f}, mergeKey: 'resize', label: 'resize')));
  }

  void rotateTo(String id, double degrees) =>
      _changed(engine.execute(RotateElements({id}, degrees, mergeKey: 'rotate')));

  // ---- view options ----
  void toggleGrid() => state = state.copyWith(showGrid: !state.showGrid);
  void toggleSnap() {
    final on = !(state.snap.gridEnabled || state.snap.guidesEnabled);
    state = state.copyWith(
      snap: state.snap.copyWith(gridEnabled: on, guidesEnabled: on),
    );
  }

  Future<void> flush() => autosave.flush();
}

final editorControllerProvider = NotifierProvider.autoDispose
    .family<EditorController, EditorViewState, String>(EditorController.new);
