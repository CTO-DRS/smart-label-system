import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:sls_assistant/sls_assistant.dart';

import '../../../shared/l10n/gen/app_localizations.dart';
import '../../library/presentation/product_picker.dart';
import '../../printing/application/required_check.dart';
import '../../smart/presentation/size_suggestion_card.dart';
import '../application/editor_controller.dart';

/// Editor commands shared by the app bar, the menu and the keyboard
/// (Ctrl+S, Ctrl+P): save now, print with the required-fields check, fill
/// from a library product, and «تراجع» after a delete.
class EditorActions {
  EditorActions(this.context, this.ref, this.designId);
  final BuildContext context;
  final WidgetRef ref;
  final String designId;

  EditorController get _ctrl => ref.read(editorControllerProvider(designId).notifier);
  AppLocalizations get l => AppLocalizations.of(context);
  void _toast(String m, {SnackBarAction? action}) {
    final messenger = ScaffoldMessenger.of(context);
    messenger.hideCurrentSnackBar();
    messenger.showSnackBar(SnackBar(content: Text(m), action: action));
  }

  Future<void> saveNow() async {
    await _ctrl.flush();
    if (context.mounted) _toast(l.savedNow);
  }

  /// Opens the print dialog; [thermal] starts it on «معاينة حرارية».
  Future<void> print({bool thermal = false}) async {
    final doc = ref.read(editorControllerProvider(designId)).document;
    if (doc == null || !await ensureRequiredFilled(context, doc)) return;
    await _ctrl.flush();
    if (context.mounted) context.go('/print/$designId${thermal ? '?view=thermal' : ''}');
  }

  Future<void> fillWithProduct() async {
    final p = await pickProduct(context, ref);
    final doc = ref.read(editorControllerProvider(designId)).document;
    if (p == null || doc == null || !context.mounted) return;
    final filled = fillFromProduct(doc, p.fields(today: DateTime.now()));
    if (identical(filled, doc)) return _toast(l.nothingToFill);
    _ctrl.replaceDocument(filled);
    _toast(l.filledFromProduct(p.name));
  }

  /// «مقاس أنسب»: suggestion sheet; applying scales the design (undoable).
  Future<void> suggestSize() async {
    final doc = ref.read(editorControllerProvider(designId)).document;
    if (doc == null) return;
    await showSizeSuggestion(context, doc, (scaled) {
      _ctrl.replaceDocument(scaled);
      _toast(l.sizeApplied);
    });
  }

  /// Shows «حُذف العنصر · تراجع» after each delete; returns the listener.
  StreamSubscription<int> listenDeletes() => _ctrl.deletions.stream.listen((n) {
    if (!context.mounted) return;
    _toast(
      n == 1 ? l.deletedLayer : l.deletedLayers(n),
      action: SnackBarAction(label: l.undo, onPressed: _ctrl.undo),
    );
  });
}
