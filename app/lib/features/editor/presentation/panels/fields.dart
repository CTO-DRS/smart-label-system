import 'package:flutter/material.dart';
import 'package:sls_core/sls_core.dart';

/// Text field that commits on submit or focus loss and validates input.
/// Shows [errorText] inline instead of applying invalid values.
class CommitField extends StatefulWidget {
  const CommitField({
    super.key,
    required this.value,
    required this.label,
    required this.onCommit,
    this.validator,
    this.keyboardType,
    this.maxLines = 1,
    this.textDirection,
  });

  final String value;
  final String label;

  /// Returns an error message, or null when the value was applied.
  final String? Function(String) onCommit;
  final String? Function(String)? validator;
  final TextInputType? keyboardType;
  final int maxLines;
  final TextDirection? textDirection;

  @override
  State<CommitField> createState() => _CommitFieldState();
}

class _CommitFieldState extends State<CommitField> {
  late final TextEditingController _c = TextEditingController(text: widget.value);
  final FocusNode _focus = FocusNode();
  String? _error;

  @override
  void initState() {
    super.initState();
    _focus.addListener(() {
      if (!_focus.hasFocus) _commit();
    });
  }

  @override
  void didUpdateWidget(CommitField old) {
    super.didUpdateWidget(old);
    if (!_focus.hasFocus && widget.value != _c.text) {
      _c.text = widget.value;
      _error = null;
    }
  }

  void _commit() {
    if (_c.text == widget.value) {
      if (_error != null) setState(() => _error = null);
      return;
    }
    final err = widget.validator?.call(_c.text) ?? widget.onCommit(_c.text);
    setState(() => _error = err);
  }

  @override
  void dispose() {
    _c.dispose();
    _focus.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => TextField(
    controller: _c,
    focusNode: _focus,
    keyboardType: widget.keyboardType,
    maxLines: widget.maxLines,
    textDirection: widget.textDirection,
    decoration: InputDecoration(labelText: widget.label, errorText: _error, errorMaxLines: 2),
    onSubmitted: (_) => _commit(),
  );
}

/// Millimetre input backed by an integer hmm value.
class MmField extends StatelessWidget {
  const MmField({
    super.key,
    required this.label,
    required this.value,
    required this.onChanged,
    this.min,
    this.max,
    required this.invalidText,
  });
  final String label;
  final int value;
  final int? min;
  final int? max;
  final String invalidText;
  final void Function(int hmm) onChanged;

  @override
  Widget build(BuildContext context) => CommitField(
    label: label,
    value: formatMm(Hmm(value)),
    keyboardType: const TextInputType.numberWithOptions(decimal: true, signed: true),
    onCommit: (t) {
      final v = parseMm(t);
      if (v == null || (min != null && v.value < min!) || (max != null && v.value > max!)) {
        return invalidText;
      }
      onChanged(v.value);
      return null;
    },
  );
}

/// Two widgets side by side with a gap.
class FieldRow extends StatelessWidget {
  const FieldRow(this.a, this.b, {super.key});
  final Widget a;
  final Widget b;

  @override
  Widget build(BuildContext context) => Row(
    children: [
      Expanded(child: a),
      const SizedBox(width: 8),
      Expanded(child: b),
    ],
  );
}
