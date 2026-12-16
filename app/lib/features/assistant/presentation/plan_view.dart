import 'package:flutter/material.dart';
import 'package:sls_assistant/sls_assistant.dart';

import '../../../designsystem/tokens.dart';
import '../../../shared/l10n/gen/app_localizations.dart';

/// What the assistant understood (chips) and the steps it will take
/// (numbered timeline). Pure presentation of an [AssistantPlan].
class PlanView extends StatelessWidget {
  const PlanView({super.key, required this.plan});
  final AssistantPlan plan;

  static String content(ContentKind k, bool ar) => switch (k) {
    ContentKind.name => ar ? 'الاسم' : 'Name',
    ContentKind.nameEn => ar ? 'الاسم الإنجليزي' : 'English name',
    ContentKind.price => ar ? 'السعر' : 'Price',
    ContentKind.barcode => ar ? 'باركود' : 'Barcode',
    ContentKind.qr => 'QR',
    ContentKind.expiry => ar ? 'الانتهاء' : 'Expiry',
    ContentKind.production => ar ? 'الإنتاج' : 'Production',
    ContentKind.serial => ar ? 'تسلسلي' : 'Serial',
    ContentKind.sku => 'SKU',
    ContentKind.unit => ar ? 'الوحدة' : 'Unit',
    ContentKind.today => ar ? 'اليوم' : 'Today',
  };

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    final t = Theme.of(context).textTheme;
    final c = Theme.of(context).colorScheme;
    final ar = Localizations.localeOf(context).languageCode == 'ar';
    final i = plan.intent;
    String n(double v) => v == v.truncateToDouble() ? '${v.toInt()}' : '$v';
    final chips = <(IconData, String)>[
      if (i.hasSize) (Icons.straighten_rounded, '${n(i.widthMm!)}×${n(i.heightMm!)} ${l.mm}'),
      if (i.count != null) (Icons.confirmation_number_outlined, l.labelsCount(i.count!)),
      if (i.copies != null) (Icons.copy_all_rounded, '${l.copiesPerRecord}: ${i.copies}'),
      if (i.copiesFromQuantity) (Icons.copy_all_rounded, l.copiesFromColumn),
      if (i.source != null) (Icons.table_chart_outlined, i.source!.name.toUpperCase()),
      if (i.hijri) (Icons.calendar_month_outlined, ar ? 'هجري' : 'Hijri'),
      for (final k in i.contents) (Icons.label_outline_rounded, content(k, ar)),
    ];
    return Column(
      key: const Key('assistant-plan'),
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Row(
          children: [
            Expanded(child: Text(l.understood, style: t.titleMedium)),
            Text(l.confidence((plan.confidence * 100).round()), style: t.labelSmall),
          ],
        ),
        const SizedBox(height: SlsSpace.sm),
        Wrap(
          spacing: SlsSpace.sm,
          runSpacing: SlsSpace.sm,
          children: [
            for (final (icon, text) in chips)
              Chip(
                avatar: Icon(icon, size: 16),
                label: Text(text),
                visualDensity: VisualDensity.compact,
              ),
          ],
        ),
        const SizedBox(height: SlsSpace.lg),
        for (final (idx, s) in plan.steps.indexed)
          _Step(n: idx + 1, text: ar ? s.ar : s.en, last: idx == plan.steps.length - 1),
        for (final q in plan.questions)
          Padding(
            padding: const EdgeInsets.only(top: SlsSpace.sm),
            child: Row(
              children: [
                Icon(Icons.help_outline_rounded, size: 18, color: c.tertiary),
                const SizedBox(width: SlsSpace.sm),
                Expanded(child: Text(q, style: t.bodyMedium)),
              ],
            ),
          ),
      ],
    );
  }
}

class _Step extends StatelessWidget {
  const _Step({required this.n, required this.text, required this.last});
  final int n;
  final String text;
  final bool last;

  @override
  Widget build(BuildContext context) {
    final c = Theme.of(context).colorScheme;
    return IntrinsicHeight(
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Column(
            children: [
              CircleAvatar(
                radius: 13,
                backgroundColor: c.primaryContainer,
                child: Text(
                  '$n',
                  style: TextStyle(
                    color: c.onPrimaryContainer,
                    fontSize: 12,
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ),
              if (!last)
                Expanded(child: VerticalDivider(width: 2, thickness: 2, color: c.outlineVariant)),
            ],
          ),
          const SizedBox(width: SlsSpace.md),
          Expanded(
            child: Padding(
              padding: const EdgeInsets.only(top: 3, bottom: SlsSpace.md),
              child: Text(text, style: Theme.of(context).textTheme.bodyMedium),
            ),
          ),
        ],
      ),
    );
  }
}
