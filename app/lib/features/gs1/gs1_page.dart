import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:sls_import/sls_import.dart';
import 'package:sls_layout/sls_layout.dart';

import '../../app/router.dart';
import '../../designsystem/label_preview.dart';
import '../../designsystem/surfaces.dart';
import '../../designsystem/tokens.dart';
import '../../shared/l10n/gen/app_localizations.dart';
import '../expiry/batch_dialog.dart';
import '../expiry/expiry_providers.dart';
import '../library/application/template_print.dart';
import '../library/presentation/product_picker.dart';
import 'gs1_form.dart';

/// «منشئ GS1» at /library/gs1: GTIN (01), expiry (17), batch (10) and
/// serial (21) checked as you type, shown as the bracketed element string
/// and as a GS1-128 or GS1 DataMatrix label preview; «أنشئ ملصقاً» opens
/// it in the editor.
class Gs1Page extends ConsumerStatefulWidget {
  const Gs1Page({super.key});
  static const templates = {false: 'g_gs1_128_100x50', true: 'g_gs1_dm_40x30'};
  @override
  ConsumerState<Gs1Page> createState() => _Gs1PageState();
}

class _Gs1PageState extends ConsumerState<Gs1Page> {
  final _c = {
    for (final k in ['gtin', 'expiry', 'batch', 'serial']) k: TextEditingController(),
  };
  ProductRecord? _product;
  bool _matrix = false;

  @override
  void dispose() {
    for (final c in _c.values) {
      c.dispose();
    }
    super.dispose();
  }

  Future<void> _pick() async {
    final p = await pickProduct(context, ref);
    if (p == null) return;
    final b = await ref.read(expiryRepositoryProvider).latestFor(p.id);
    setState(() {
      _product = p;
      _c['gtin']!.text = p.barcode ?? '';
      if (b != null) {
        _c['expiry']!.text = expiryDate(b.expiry);
        _c['batch']!.text = b.batch ?? '';
      }
    });
  }

  Map<String, String> _record(String bracketed) => {
    'gs1': bracketed,
    'name_ar': ?_product?.name,
    if (_c['gtin']!.text.trim().isNotEmpty) 'barcode': _c['gtin']!.text.trim(),
    if (_c['expiry']!.text.trim().isNotEmpty) 'expiry': _c['expiry']!.text.trim(),
    if (_c['batch']!.text.trim().isNotEmpty) 'batch': _c['batch']!.text.trim(),
    if (_c['serial']!.text.trim().isNotEmpty) 'serial': _c['serial']!.text.trim(),
  };

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    final today = ref.watch(expiryClockProvider)();
    final dateText = _c['expiry']!.text.trim();
    final date = dateText.isEmpty ? null : parseExpiryDate(dateText);
    final r = dateText.isNotEmpty && date == null
        ? (bracketed: null, error: l.gs1ErrDate)
        : buildGs1(
            l,
            gtin: _c['gtin']!.text,
            expiry: date,
            batch: _c['batch']!.text,
            serial: _c['serial']!.text,
            today: today,
          );
    final template = builtInTemplate(Gs1Page.templates[_matrix]!)!;
    final preview = r.bracketed == null
        ? null
        : MergeEngine.prefill(template.instantiate(id: 'gs1-preview'), _record(r.bracketed!));
    Widget field(String k, String label, {String? hint}) => Padding(
      padding: const EdgeInsets.only(bottom: SlsSpace.sm),
      child: TextField(
        key: Key('gs1-$k'),
        controller: _c[k],
        textDirection: TextDirection.ltr,
        onChanged: (_) => setState(() {}),
        decoration: InputDecoration(labelText: label, hintText: hint),
      ),
    );
    return Scaffold(
      appBar: AppBar(
        title: Text(l.gs1Title),
        leading: IconButton(
          tooltip: MaterialLocalizations.of(context).backButtonTooltip,
          icon: const BackButtonIcon(),
          onPressed: () => context.canPop() ? context.pop() : context.go(Routes.library),
        ),
      ),
      body: ListView(
        // The shell's bar is drawn over the body (extendBody), which puts its
        // height and the safe area in padding.bottom; the centre + button
        // rises above the bar, so clear that too.
        padding: EdgeInsets.fromLTRB(
          SlsSpace.lg,
          SlsSpace.md,
          SlsSpace.lg,
          MediaQuery.paddingOf(context).bottom + SlsSpace.xxxl,
        ),
        children: [
          OutlinedButton.icon(
            key: const Key('gs1-product'),
            onPressed: _pick,
            icon: const Icon(Icons.inventory_2_outlined),
            label: Text(_product?.name ?? l.gs1FromLibrary),
          ),
          const SizedBox(height: SlsSpace.md),
          field('gtin', l.gs1Gtin, hint: '6281007031233'),
          field('expiry', l.gs1Expiry, hint: '2027-12-31'),
          field('batch', l.gs1Batch),
          field('serial', l.gs1Serial),
          SegmentedButton<bool>(
            key: const Key('gs1-symbology'),
            segments: [
              ButtonSegment(value: false, label: Text(l.gs1Linear)),
              ButtonSegment(value: true, label: Text(l.matrixGs1Dm)),
            ],
            selected: {_matrix},
            onSelectionChanged: (v) => setState(() => _matrix = v.first),
          ),
          const SizedBox(height: SlsSpace.md),
          SlsCard(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                if (r.error != null)
                  Text(
                    r.error!,
                    key: const Key('gs1-error'),
                    style: TextStyle(color: Theme.of(context).colorScheme.error),
                  )
                else ...[
                  // One line, scaled down: element strings have no spaces to wrap at.
                  FittedBox(
                    fit: BoxFit.scaleDown,
                    alignment: AlignmentDirectional.centerStart,
                    child: SelectableText(
                      r.bracketed!,
                      key: const Key('gs1-result'),
                      textDirection: TextDirection.ltr,
                      maxLines: 1,
                      style: Theme.of(context).textTheme.titleMedium,
                    ),
                  ),
                  const SizedBox(height: SlsSpace.sm),
                  AspectRatio(
                    aspectRatio: template.width / template.height,
                    child: LabelPreview(document: preview!),
                  ),
                ],
                const SizedBox(height: SlsSpace.sm),
                Text(l.gs1Note, style: Theme.of(context).textTheme.bodySmall),
              ],
            ),
          ),
          const SizedBox(height: SlsSpace.md),
          Wrap(
            spacing: SlsSpace.sm,
            runSpacing: SlsSpace.sm,
            children: [
              OutlinedButton.icon(
                key: const Key('gs1-copy'),
                onPressed: r.bracketed == null
                    ? null
                    : () async {
                        await Clipboard.setData(ClipboardData(text: r.bracketed!));
                        if (!context.mounted) return;
                        ScaffoldMessenger.of(
                          context,
                        ).showSnackBar(SnackBar(content: Text(l.gs1Copied)));
                      },
                icon: const Icon(Icons.copy_rounded),
                label: Text(l.gs1Copy),
              ),
              FilledButton.icon(
                key: const Key('gs1-create'),
                onPressed: r.bracketed == null
                    ? null
                    : () async {
                        final id = await createPrefilled(
                          ref,
                          template.id,
                          _record(r.bracketed!),
                          name: _product?.name ?? template.nameAr,
                        );
                        if (id != null && context.mounted) context.go(Routes.editor(id));
                      },
                icon: const Icon(Icons.edit_rounded),
                label: Text(l.gs1Create),
              ),
            ],
          ),
        ],
      ),
    );
  }
}
