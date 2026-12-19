import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:sls_core/sls_core.dart';

import '../../app/providers.dart';
import '../../app/router.dart';
import '../../designsystem/surfaces.dart';
import '../../designsystem/tokens.dart';
import '../../shared/l10n/gen/app_localizations.dart';
import '../library/application/template_print.dart';

const scaleLayoutKey = 'scale.layout';

/// Integer field units of [text] (kg or SAR) for [decimals], or null.
int? fieldUnits(String text, int decimals) {
  final v = double.tryParse(text.trim());
  if (v == null || v < 0) return null;
  var f = 1;
  for (var i = 0; i < decimals; i++) {
    f *= 10;
  }
  return (v * f).round();
}

/// «ملصق الميزان» at /library/scale: the variable-measure EAN-13 layout of
/// the user's store (prefix 20–29, item digits, weight or price digits,
/// decimals, price check digit) entered by the user and saved in settings,
/// with a try-out that builds the 13 digits and the total price.
class ScalePage extends ConsumerStatefulWidget {
  const ScalePage({super.key});
  @override
  ConsumerState<ScalePage> createState() => _ScalePageState();
}

class _ScalePageState extends ConsumerState<ScalePage> {
  final _c = {
    for (final k in ['prefix', 'item', 'value', 'dec', 'code', 'amount', 'unit'])
      k: TextEditingController(),
  };
  VmValueKind _kind = VmValueKind.weight;
  bool _pcd = false;

  @override
  void initState() {
    super.initState();
    () async {
      final j = await ref.read(settingsRepositoryProvider).read(scaleLayoutKey);
      final lay = j is Map ? VariableMeasureLayout.fromJson(j.cast<String, Object?>()) : null;
      if (lay == null || !mounted) return;
      setState(() {
        _c['prefix']!.text = lay.prefix;
        _c['item']!.text = '${lay.itemDigits}';
        _c['value']!.text = '${lay.valueDigits}';
        _c['dec']!.text = '${lay.decimals}';
        _kind = lay.kind;
        _pcd = lay.priceCheckDigit;
      });
    }();
  }

  @override
  void dispose() {
    for (final c in _c.values) {
      c.dispose();
    }
    super.dispose();
  }

  int _int(String k) => int.tryParse(_c[k]!.text.trim()) ?? 0;

  VariableMeasureLayout get _layout => VariableMeasureLayout(
    prefix: _c['prefix']!.text.trim(),
    itemDigits: _int('item'),
    kind: _kind,
    valueDigits: _int('value'),
    decimals: _int('dec'),
    priceCheckDigit: _pcd,
  );

  String _layoutError(AppLocalizations l, VariableMeasureLayout lay) => switch (lay.error) {
    'prefix' => l.scaleErrPrefix,
    'value_digits' => l.scaleErrPcd,
    'decimals' => l.scaleErrDecimals,
    _ => l.scaleErrDigits(
      lay.prefix.length + lay.itemDigits + (lay.priceCheckDigit ? 1 : 0) + lay.valueDigits,
    ),
  };

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    final lay = _layout;
    final ok = lay.error == null;
    String? code, total, err;
    if (ok && _c['code']!.text.isNotEmpty && _c['amount']!.text.isNotEmpty) {
      final v = fieldUnits(_c['amount']!.text, lay.decimals);
      try {
        if (v == null) throw ArgumentError('amount');
        code = lay.encode(_c['code']!.text.trim(), v);
        final unit = fieldUnits(_c['unit']!.text, 2);
        if (lay.kind == VmValueKind.weight && unit != null && lay.decimals == 3) {
          total = formatSar(priceForWeight(v, unit));
        } else if (lay.kind == VmValueKind.price) {
          total = formatSar(lay.decimals == 2 ? v : fieldUnits(_c['amount']!.text, 2)!);
        }
      } on ArgumentError {
        err = l.scaleErrValue(lay.itemDigits, lay.valueDigits);
      }
    }
    Widget f(String k, String label, {double? width}) => SizedBox(
      width: width,
      child: TextField(
        key: Key('scale-$k'),
        controller: _c[k],
        textDirection: TextDirection.ltr,
        keyboardType: TextInputType.number,
        onChanged: (_) => setState(() {}),
        decoration: InputDecoration(labelText: label),
      ),
    );
    return Scaffold(
      appBar: AppBar(
        title: Text(l.scaleTitle),
        leading: IconButton(
          tooltip: MaterialLocalizations.of(context).backButtonTooltip,
          icon: const BackButtonIcon(),
          onPressed: () => context.canPop() ? context.pop() : context.go(Routes.library),
        ),
      ),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(SlsSpace.lg, SlsSpace.md, SlsSpace.lg, 120),
        children: [
          SlsCard(
            color: Theme.of(context).colorScheme.secondaryContainer.withValues(alpha: 0.4),
            child: Text(l.scaleNote, key: const Key('scale-note')),
          ),
          const SizedBox(height: SlsSpace.md),
          Wrap(
            spacing: SlsSpace.sm,
            runSpacing: SlsSpace.sm,
            children: [
              f('prefix', l.scalePrefix, width: 150),
              f('item', l.scaleItemDigits, width: 150),
              f('value', l.scaleValueDigits, width: 150),
              f('dec', l.scaleDecimals, width: 150),
            ],
          ),
          const SizedBox(height: SlsSpace.sm),
          SegmentedButton<VmValueKind>(
            segments: [
              ButtonSegment(value: VmValueKind.weight, label: Text(l.scaleKindWeight)),
              ButtonSegment(value: VmValueKind.price, label: Text(l.scaleKindPrice)),
            ],
            selected: {_kind},
            onSelectionChanged: (v) => setState(() => _kind = v.first),
          ),
          SwitchListTile(
            key: const Key('scale-pcd'),
            contentPadding: EdgeInsets.zero,
            title: Text(l.scalePcd),
            value: _pcd,
            onChanged: (v) => setState(() => _pcd = v),
          ),
          Text(
            ok ? l.scaleLayoutOk : _layoutError(l, lay),
            key: const Key('scale-layout-status'),
            style: TextStyle(color: ok ? null : Theme.of(context).colorScheme.error),
          ),
          const SizedBox(height: SlsSpace.sm),
          Align(
            alignment: AlignmentDirectional.centerStart,
            child: FilledButton.tonal(
              key: const Key('scale-save'),
              onPressed: ok
                  ? () async {
                      await ref
                          .read(settingsRepositoryProvider)
                          .write(scaleLayoutKey, lay.toJson());
                      if (!context.mounted) return;
                      ScaffoldMessenger.of(
                        context,
                      ).showSnackBar(SnackBar(content: Text(l.scaleSaved)));
                    }
                  : null,
              child: Text(l.scaleSave),
            ),
          ),
          const Divider(height: SlsSpace.xl),
          Text(l.scaleTry, style: Theme.of(context).textTheme.titleSmall),
          const SizedBox(height: SlsSpace.sm),
          Wrap(
            spacing: SlsSpace.sm,
            runSpacing: SlsSpace.sm,
            children: [
              f('code', l.scaleItemCode, width: 150),
              f(
                'amount',
                _kind == VmValueKind.weight ? l.scaleWeightKg : l.scalePriceSar,
                width: 150,
              ),
              if (_kind == VmValueKind.weight) f('unit', l.scaleUnitPrice, width: 150),
            ],
          ),
          const SizedBox(height: SlsSpace.sm),
          if (err != null) Text(err, style: TextStyle(color: Theme.of(context).colorScheme.error)),
          if (code != null) ...[
            SelectableText(
              code,
              key: const Key('scale-code'),
              textDirection: TextDirection.ltr,
              style: Theme.of(context).textTheme.headlineSmall,
            ),
            if (total != null) Text(l.scaleTotal(total), key: const Key('scale-total')),
            const SizedBox(height: SlsSpace.sm),
            Align(
              alignment: AlignmentDirectional.centerStart,
              child: FilledButton.icon(
                key: const Key('scale-create'),
                onPressed: () async {
                  final id = await createPrefilled(ref, 'g_scale_58x40', {
                    'barcode': code,
                    if (_kind == VmValueKind.weight) 'weight': _c['amount']!.text.trim(),
                    if (_c['unit']!.text.trim().isNotEmpty) 'unit_price': _c['unit']!.text.trim(),
                    'total': ?total,
                  });
                  if (id != null && context.mounted) context.go(Routes.editor(id));
                },
                icon: const Icon(Icons.edit_rounded),
                label: Text(l.scaleCreate),
              ),
            ),
          ],
        ],
      ),
    );
  }
}
