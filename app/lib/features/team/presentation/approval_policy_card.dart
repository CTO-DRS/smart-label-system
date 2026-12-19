import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../app/providers.dart';
import '../../../data/repositories/design_repository.dart';
import '../../../designsystem/components.dart';
import '../../../designsystem/tokens.dart';
import '../../../shared/l10n/gen/app_localizations.dart';
import '../application/team_controller.dart';

final _designsProvider = StreamProvider.autoDispose<List<DesignSummary>>(
  (ref) => ref.watch(designRepositoryProvider).watchRecent(limit: 200),
);

/// «موافقة الطباعة»: off by default; operator jobs over N labels or on the
/// chosen designs need a supervisor's or admin's PIN.
class ApprovalPolicyCard extends ConsumerStatefulWidget {
  const ApprovalPolicyCard({super.key});
  @override
  ConsumerState<ApprovalPolicyCard> createState() => _ApprovalPolicyCardState();
}

class _ApprovalPolicyCardState extends ConsumerState<ApprovalPolicyCard> {
  late final _max = TextEditingController(
    text: ref.read(teamProvider).policy.maxLabels?.toString() ?? '',
  );

  @override
  void dispose() {
    _max.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    final t = Theme.of(context).textTheme;
    final p = ref.watch(teamProvider).policy;
    final ctrl = ref.read(teamProvider.notifier);
    final designs = ref.watch(_designsProvider).value ?? const [];
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        SectionHeader(l.approvalPolicyTitle),
        SwitchListTile(
          key: const Key('approval-enabled'),
          contentPadding: EdgeInsets.zero,
          title: Text(l.approvalPolicySwitch),
          subtitle: Text(l.approvalPolicyHelp, style: t.bodySmall),
          value: p.enabled,
          onChanged: (v) => ctrl.setPolicy(p.copyWith(enabled: v)),
        ),
        if (p.enabled) ...[
          TextField(
            key: const Key('approval-max'),
            controller: _max,
            keyboardType: TextInputType.number,
            textDirection: TextDirection.ltr,
            inputFormatters: [FilteringTextInputFormatter.digitsOnly],
            decoration: InputDecoration(
              labelText: l.approvalMaxLabels,
              helperText: l.approvalMaxHelp,
            ),
            onChanged: (v) => ctrl.setPolicy(p.copyWith(maxLabels: () => int.tryParse(v))),
          ),
          const SizedBox(height: SlsSpace.md),
          Text(l.approvalTemplates, style: t.titleSmall),
          const SizedBox(height: SlsSpace.xs),
          if (designs.isEmpty) Text(l.approvalNoDesigns, style: t.bodySmall),
          Wrap(
            spacing: SlsSpace.xs,
            runSpacing: SlsSpace.xs,
            children: [
              for (final d in designs)
                FilterChip(
                  key: Key('approval-design-${d.id}'),
                  label: Text(d.name),
                  selected: p.templateIds.contains(d.id),
                  onSelected: (on) => ctrl.setPolicy(
                    p.copyWith(
                      templateIds: on
                          ? {...p.templateIds, d.id}
                          : ({...p.templateIds}..remove(d.id)),
                    ),
                  ),
                ),
            ],
          ),
          const SizedBox(height: SlsSpace.sm),
          Text(l.approvalSameDeviceNote, style: t.bodySmall),
        ],
      ],
    );
  }
}
