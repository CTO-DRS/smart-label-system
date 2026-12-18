import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:sls_printing/sls_printing.dart';

import '../../../designsystem/tokens.dart';
import '../../../shared/l10n/gen/app_localizations.dart';
import '../application/queue_providers.dart';
import 'queue_page.dart';

/// Asks what came out of a chunk whose send broke midway. Nothing is sent
/// again until the user answers, so no label prints twice by accident.
class UncertainCard extends ConsumerWidget {
  const UncertainCard({super.key, required this.job});
  final QueueJob job;

  Future<void> _answer(WidgetRef ref, UncertainAnswer a, {int? unit}) async =>
      (await ref.read(queueEngineProvider.future)).resolveUncertain(job.id, a, fromUnit: unit);

  Future<void> _some(BuildContext context, WidgetRef ref) async {
    final u = job.uncertain!;
    final first = rowOf(job, u.from), last = rowOf(job, u.end - 1);
    final row = await showDialog<int>(
      context: context,
      builder: (_) => _RowDialog(first: first, last: last),
    );
    if (row != null) await _answer(ref, UncertainAnswer.someFrom, unit: u.from + row - first);
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l = AppLocalizations.of(context);
    final t = Theme.of(context);
    final u = job.uncertain!;
    return Container(
      key: const Key('queue-uncertain'),
      margin: const EdgeInsets.symmetric(vertical: SlsSpace.sm),
      padding: const EdgeInsets.all(SlsSpace.md),
      decoration: BoxDecoration(
        color: t.colorScheme.errorContainer,
        borderRadius: BorderRadius.circular(SlsRadius.md),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Text(
            l.queueUncertainTitle,
            style: t.textTheme.titleSmall?.copyWith(color: t.colorScheme.onErrorContainer),
          ),
          const SizedBox(height: SlsSpace.xs),
          Text(
            l.queueUncertainBody(
              '${rowOf(job, u.from)}',
              '${rowOf(job, u.end - 1)}',
              '${u.labels}',
            ),
            style: TextStyle(color: t.colorScheme.onErrorContainer),
          ),
          const SizedBox(height: SlsSpace.sm),
          FilledButton(
            key: const Key('queue-none-printed'),
            onPressed: () => _answer(ref, UncertainAnswer.nonePrinted),
            child: Text(l.queueNonePrinted),
          ),
          OutlinedButton(
            key: const Key('queue-all-printed'),
            onPressed: () => _answer(ref, UncertainAnswer.allPrinted),
            child: Text(l.queueAllPrinted),
          ),
          TextButton(
            key: const Key('queue-some-printed'),
            onPressed: () => _some(context, ref),
            child: Text(l.queueSomePrinted),
          ),
        ],
      ),
    );
  }
}

/// Asks for the row to continue from (owns its text controller).
class _RowDialog extends StatefulWidget {
  const _RowDialog({required this.first, required this.last});
  final int first, last;
  @override
  State<_RowDialog> createState() => _RowDialogState();
}

class _RowDialogState extends State<_RowDialog> {
  final _ctl = TextEditingController();

  @override
  void dispose() {
    _ctl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    return AlertDialog(
      title: Text(l.queueFromRowTitle),
      content: TextField(
        key: const Key('queue-from-row'),
        controller: _ctl,
        autofocus: true,
        keyboardType: TextInputType.number,
        inputFormatters: [FilteringTextInputFormatter.digitsOnly],
        decoration: InputDecoration(
          helperText: l.queueFromRowHint('${widget.first}', '${widget.last}'),
        ),
      ),
      actions: [
        TextButton(onPressed: () => Navigator.pop(context), child: Text(l.cancel)),
        FilledButton(
          key: const Key('queue-from-row-ok'),
          onPressed: () {
            final n = int.tryParse(_ctl.text);
            if (n != null && n >= widget.first && n <= widget.last) Navigator.pop(context, n);
          },
          child: Text(l.queueResume),
        ),
      ],
    );
  }
}
