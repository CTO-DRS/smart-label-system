import 'package:flutter/gestures.dart' show kDoubleTapTimeout;
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:sls_core/sls_core.dart';

/// Which text element is being edited in place on the canvas (per design).
/// Set by a double tap on the canvas, by Enter/F2, or by the "Edit text"
/// button in the contextual toolbar.
class InlineEditTarget extends Notifier<String?> {
  InlineEditTarget(this.designId);
  final String designId;
  @override
  String? build() => null;
  void start(String id) => state = id;

  // Kept here, not in the canvas state, because the canvas can be rebuilt
  // between the two taps of a double tap.
  ({Duration at, String id})? _lastTap;

  /// Records a tap on [id] (null = empty space); true when it is the second
  /// tap on the same element within the double-tap timeout.
  bool isSecondTap(String? id, Duration now) {
    final last = _lastTap;
    final second =
        id != null && last != null && last.id == id && now - last.at < kDoubleTapTimeout;
    _lastTap = id == null || second ? null : (at: now, id: id);
    return second;
  }

  void stop() => state = null;
}

final inlineEditProvider = NotifierProvider.family<InlineEditTarget, String?, String>(
  InlineEditTarget.new,
);

/// Hmm per typographic point (1 pt = 25.4/72 mm).
const double hmmPerPoint = 2540 / 72;

/// A text field laid over a text element on the canvas. Enter commits a
/// one-line text (Ctrl+Enter a multi-line one), tapping outside commits,
/// Escape cancels.
class InlineTextEditor extends StatefulWidget {
  const InlineTextEditor({
    super.key,
    required this.element,
    required this.rect,
    required this.fontPx,
    required this.onCommit,
    required this.onCancel,
  });
  final TextElement element;
  final Rect rect;
  final double fontPx;
  final ValueChanged<String> onCommit;
  final VoidCallback onCancel;

  @override
  State<InlineTextEditor> createState() => _InlineTextEditorState();
}

class _InlineTextEditorState extends State<InlineTextEditor> {
  late final TextEditingController _text = TextEditingController(text: widget.element.text)
    ..selection = TextSelection(baseOffset: 0, extentOffset: widget.element.text.length);
  final FocusNode _focus = FocusNode();
  bool _done = false;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) _focus.requestFocus();
    });
  }

  @override
  void dispose() {
    _text.dispose();
    _focus.dispose();
    super.dispose();
  }

  void _commit() {
    if (_done) return;
    _done = true;
    widget.onCommit(_text.text);
  }

  void _cancel() {
    if (_done) return;
    _done = true;
    widget.onCancel();
  }

  @override
  Widget build(BuildContext context) {
    final single = widget.element.maxLines == 1;
    final font = widget.fontPx.clamp(11.0, 64.0);
    final r = widget.rect;
    final rect = Rect.fromLTWH(
      r.left - 4,
      r.top - 4,
      r.width.clamp(140.0, 2000.0) + 8,
      (single ? font * 1.9 : r.height.clamp(font * 3, 2000.0)) + 8,
    );
    final st = widget.element.style;
    final c = Theme.of(context).colorScheme;
    return Positioned.fromRect(
      rect: rect,
      child: CallbackShortcuts(
        bindings: {
          const SingleActivator(LogicalKeyboardKey.escape): _cancel,
          const SingleActivator(LogicalKeyboardKey.enter, control: true): _commit,
        },
        child: Material(
          elevation: 6,
          color: c.surface,
          borderRadius: BorderRadius.circular(6),
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
            child: TextField(
              key: const Key('inline-text-editor'),
              controller: _text,
              focusNode: _focus,
              maxLines: single ? 1 : null,
              expands: !single,
              style: TextStyle(
                fontSize: font,
                fontWeight: st.bold ? FontWeight.bold : FontWeight.normal,
                fontStyle: st.italic ? FontStyle.italic : FontStyle.normal,
                color: c.onSurface,
              ),
              textAlign: switch (st.align) {
                TextAlignment.center => TextAlign.center,
                TextAlignment.end => TextAlign.end,
                TextAlignment.start => TextAlign.start,
              },
              decoration: const InputDecoration.collapsed(hintText: ''),
              onSubmitted: (_) => _commit(),
              onTapOutside: (_) => _commit(),
            ),
          ),
        ),
      ),
    );
  }
}
