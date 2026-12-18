import 'dart:typed_data';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:sls_layout/sls_layout.dart' show builtInTemplate;
import 'package:sls_core/sls_core.dart';
import 'package:sls_import/sls_import.dart';

import '../../smart/application/smart_providers.dart';
import '../../../app/providers.dart';
import '../../../designsystem/tokens.dart';
import '../../../shared/files/file_access.dart';
import '../../../shared/l10n/gen/app_localizations.dart';
import '../../../shared/validation/validators.dart';
import '../../scan/barcode_scanner.dart';
import '../../templates/presentation/gallery_page.dart';
import '../application/library_providers.dart';

/// Add or edit one product. Fields validate inline while typing; the bar
/// code can be scanned (Android). Returns the saved product id.
Future<String?> showProductForm(BuildContext context, {ProductRecord? product, String? barcode}) =>
    showDialog<String>(
      context: context,
      builder: (_) => ProductForm(product: product, barcode: barcode),
    );

class ProductForm extends ConsumerStatefulWidget {
  const ProductForm({super.key, this.product, this.barcode});
  final ProductRecord? product;
  final String? barcode;
  @override
  ConsumerState<ProductForm> createState() => _ProductFormState();
}

class _ProductFormState extends ConsumerState<ProductForm> {
  final _form = GlobalKey<FormState>();
  late final ProductRecord? _p = widget.product;
  late final _c = {
    'name': TextEditingController(text: _p?.name ?? ''),
    'sku': TextEditingController(text: _p?.sku ?? ''),
    'barcode': TextEditingController(text: _p?.barcode ?? widget.barcode ?? ''),
    'price': TextEditingController(text: _p == null ? '' : _p.priceText),
    'currency': TextEditingController(text: _p?.currency ?? 'SAR'),
    'unit': TextEditingController(text: _p?.unit ?? ''),
    'days': TextEditingController(text: _p?.expiryDays?.toString() ?? ''),
    'notes': TextEditingController(text: _p?.notes ?? ''),
  };
  late String? _image = _p?.imageAssetId;
  late String? _template = _p?.defaultTemplateId;
  String? _dupError, _info;

  @override
  void dispose() {
    for (final c in _c.values) {
      c.dispose();
    }
    super.dispose();
  }

  String? _opt(String k) => _c[k]!.text.trim().isEmpty ? null : _c[k]!.text.trim();

  Future<void> _scan() async {
    final l = AppLocalizations.of(context);
    final r = await scanAndLookup(context, ref);
    if (r == null || !mounted) return;
    setState(() {
      _c['barcode']!.text = r.code;
      _info = r.off != null
          ? l.offFound(r.off!.displayName)
          : r.offFailed
          ? l.offFailed
          : null;
      if (r.off != null && _c['name']!.text.trim().isEmpty) _c['name']!.text = r.off!.displayName;
    });
  }

  Future<void> _pickImage() async {
    final l = AppLocalizations.of(context);
    try {
      final f = await ref
          .read(fileAccessProvider)
          .open(label: l.imageFiles, extensions: const ['png', 'jpg', 'jpeg']);
      final h = f == null ? null : sniffImage(f.bytes);
      if (f == null || h == null) return;
      final id = await ref
          .read(assetRepositoryProvider)
          .put(LabelAsset(bytes: Uint8List.fromList(f.bytes), mime: h.mime));
      setState(() => _image = id);
    } on Object catch (e) {
      setState(() => _info = l.operationFailed('$e'));
    }
  }

  Future<void> _save() async {
    setState(() => _dupError = null);
    if (!(_form.currentState?.validate() ?? false)) return;
    final l = AppLocalizations.of(context);
    final repo = ref.read(productRepositoryProvider);
    final code = _opt('barcode') == null ? null : latinDigits(_opt('barcode')!);
    if (code != null) {
      final other = await repo.byBarcode(code);
      if (other != null && other.id != _p?.id) {
        setState(() => _dupError = l.productDuplicateBarcode(other.name));
        return;
      }
    }
    final p = ProductRecord(
      id: _p?.id ?? '',
      name: _c['name']!.text.trim(),
      sku: _c['sku']!.text.trim(),
      barcode: code,
      priceMinor: parsePriceMinor(_c['price']!.text) ?? 0,
      currency: _c['currency']!.text.trim().toUpperCase(),
      unit: _opt('unit'),
      expiryDays: _opt('days') == null ? null : int.parse(latinDigits(_opt('days')!)),
      notes: _opt('notes'),
      imageAssetId: _image,
      defaultTemplateId: _template,
    );
    final id = await repo.save(p);
    ref.read(guidanceMemoryProvider.notifier).master('library');
    if (mounted) Navigator.pop(context, id);
  }

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    final v = Validators(l);
    final scan = ref.watch(barcodeScannerProvider).available;
    Widget f(
      String k,
      String label, {
      String? Function(String?)? validator,
      TextInputType? type,
      Widget? suffix,
      String? error,
    }) => Padding(
      padding: const EdgeInsets.only(bottom: SlsSpace.md),
      child: TextFormField(
        key: Key('product-$k'),
        controller: _c[k],
        keyboardType: type,
        validator: validator,
        autovalidateMode: AutovalidateMode.onUserInteraction,
        decoration: InputDecoration(labelText: label, suffixIcon: suffix, errorText: error),
      ),
    );
    return AlertDialog(
      title: Text((_p?.id ?? '').isEmpty ? l.addProduct : l.editProduct),
      content: SizedBox(
        width: 420,
        child: Form(
          key: _form,
          child: SingleChildScrollView(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                f('name', l.productName, validator: (s) => v.required(s) ?? v.maxLen(s, 300)),
                f(
                  'barcode',
                  l.productBarcode,
                  validator: v.barcode,
                  type: TextInputType.number,
                  error: _dupError,
                  suffix: scan
                      ? IconButton(
                          key: const Key('product-scan'),
                          tooltip: l.scanBarcode,
                          icon: const Icon(Icons.qr_code_scanner_rounded),
                          onPressed: _scan,
                        )
                      : null,
                ),
                if (_info != null)
                  Padding(
                    padding: const EdgeInsets.only(bottom: SlsSpace.md),
                    child: Text(_info!, key: const Key('product-info')),
                  ),
                Row(
                  children: [
                    Expanded(
                      flex: 2,
                      child: f(
                        'price',
                        l.productPrice,
                        validator: v.price,
                        type: const TextInputType.numberWithOptions(decimal: true),
                      ),
                    ),
                    const SizedBox(width: SlsSpace.sm),
                    Expanded(child: f('currency', l.productCurrency, validator: v.currency)),
                  ],
                ),
                Row(
                  children: [
                    Expanded(child: f('sku', l.productSku)),
                    const SizedBox(width: SlsSpace.sm),
                    Expanded(child: f('unit', l.productUnit)),
                  ],
                ),
                f('days', l.productExpiryDays, validator: v.days, type: TextInputType.number),
                f('notes', l.productNotes),
                _templateRow(l),
                Align(
                  alignment: AlignmentDirectional.centerStart,
                  child: TextButton.icon(
                    key: const Key('product-image'),
                    onPressed: _pickImage,
                    icon: Icon(_image == null ? Icons.add_photo_alternate_outlined : Icons.check),
                    label: Text(l.productImage),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
      actions: [
        TextButton(onPressed: () => Navigator.pop(context), child: Text(l.cancel)),
        FilledButton(key: const Key('product-save'), onPressed: _save, child: Text(l.save)),
      ],
    );
  }

  /// «القالب عند الطباعة»: a gallery or catalog template used by «اطبع بالقالب».
  Widget _templateRow(AppLocalizations l) {
    final ar = Localizations.localeOf(context).languageCode == 'ar';
    final t = _template == null ? null : builtInTemplate(_template!);
    final name = t == null
        ? l.productTemplateNone
        : '${ar ? t.nameAr : t.nameEn} · \u2066${t.sizeLabel}\u2069';
    return Row(
      children: [
        Expanded(
          child: Text('${l.productTemplate}: $name', maxLines: 2, overflow: TextOverflow.ellipsis),
        ),
        TextButton(
          key: const Key('product-template'),
          onPressed: () async {
            final id = await pickGalleryTemplate(context);
            if (id != null) setState(() => _template = id);
          },
          child: Text(l.productTemplatePick),
        ),
        if (_template != null)
          IconButton(
            key: const Key('product-template-clear'),
            tooltip: l.productTemplateNone,
            icon: const Icon(Icons.close_rounded),
            onPressed: () => setState(() => _template = null),
          ),
      ],
    );
  }
}
