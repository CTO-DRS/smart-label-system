import 'package:flutter/material.dart';
import 'package:sls_core/sls_core.dart';

import '../../../shared/l10n/gen/app_localizations.dart';
import '../../designs/design_service.dart';

typedef NewLabelSpec = ({String name, int width, int height});

/// Asks for a name and size (mm). Width is limited to the 104 mm print head.
Future<NewLabelSpec?> showNewLabelDialog(BuildContext context) =>
    showDialog<NewLabelSpec>(context: context, builder: (_) => const _NewLabelDialog());

class _NewLabelDialog extends StatefulWidget {
  const _NewLabelDialog();
  @override
  State<_NewLabelDialog> createState() => _NewLabelDialogState();
}

class _NewLabelDialogState extends State<_NewLabelDialog> {
  final _name = TextEditingController();
  final _w = TextEditingController(text: '50');
  final _h = TextEditingController(text: '25');
  String? _error;
  static const _presets = [(50, 25), (40, 30), (58, 40), (100, 50), (100, 150)];

  @override
  void dispose() {
    _name.dispose();
    _w.dispose();
    _h.dispose();
    super.dispose();
  }

  /// Inline message under a size field while typing.
  String? _mmError(AppLocalizations l, String v) {
    if (v.trim().isEmpty) return l.vRequired;
    return parseMm(v) == null ? l.vNumber : null;
  }

  void _submit() {
    final l = AppLocalizations.of(context);
    final w = parseMm(_w.text), h = parseMm(_h.text);
    if (w == null || h == null || !DesignService.isValidSize(w.value, h.value)) {
      setState(() => _error = l.invalidSize);
      return;
    }
    final name = _name.text.trim().isEmpty ? l.untitled : _name.text.trim();
    Navigator.pop(context, (name: name, width: w.value, height: h.value));
  }

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    return AlertDialog(
      title: Text(l.newLabelTitle),
      content: SizedBox(
        width: 360,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            TextField(
              key: const Key('new-name'),
              controller: _name,
              decoration: InputDecoration(labelText: l.labelName),
            ),
            const SizedBox(height: 12),
            Row(
              children: [
                Expanded(
                  child: TextField(
                    key: const Key('new-w'),
                    controller: _w,
                    keyboardType: TextInputType.number,
                    onChanged: (_) => setState(() => _error = null),
                    decoration: InputDecoration(
                      labelText: l.widthMm,
                      errorText: _mmError(l, _w.text),
                    ),
                  ),
                ),
                const SizedBox(width: 8),
                Expanded(
                  child: TextField(
                    key: const Key('new-h'),
                    controller: _h,
                    keyboardType: TextInputType.number,
                    onChanged: (_) => setState(() => _error = null),
                    decoration: InputDecoration(
                      labelText: l.heightMm,
                      errorText: _mmError(l, _h.text),
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 12),
            Wrap(
              spacing: 6,
              runSpacing: 6,
              children: [
                for (final (w, h) in _presets)
                  ActionChip(
                    label: Text('$w×$h'),
                    onPressed: () => setState(() {
                      _w.text = '$w';
                      _h.text = '$h';
                    }),
                  ),
              ],
            ),
            if (_error != null)
              Padding(
                padding: const EdgeInsets.only(top: 8),
                child: Text(_error!, style: TextStyle(color: Theme.of(context).colorScheme.error)),
              ),
          ],
        ),
      ),
      actions: [
        TextButton(onPressed: () => Navigator.pop(context), child: Text(l.cancel)),
        FilledButton(key: const Key('new-create'), onPressed: _submit, child: Text(l.create)),
      ],
    );
  }
}
