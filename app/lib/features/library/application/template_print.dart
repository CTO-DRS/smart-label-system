import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:sls_assistant/sls_assistant.dart';
import 'package:sls_core/sls_core.dart';
import 'package:sls_import/sls_import.dart';
import 'package:sls_layout/sls_layout.dart';
import 'package:uuid/uuid.dart';

import '../../../shared/l10n/gen/app_localizations.dart';
import '../../designs/design_service.dart';
import '../../expiry/expiry_providers.dart';
import '../../templates/presentation/gallery_page.dart';
import 'library_providers.dart';

/// The record a built-in template is prefilled with for one product: the
/// library fields plus the gallery's names (`name_ar`, `price` as a plain
/// number) and, from [batch], `expiry`, `batch` and a GS1 element string
/// `gs1` ((01) from the bar code when it is a GTIN, (17), (10)).
Map<String, String> productLabelRecord(ProductRecord p, {ExpiryBatch? batch, DateTime? today}) {
  final day = today ?? DateTime.now();
  String? gs1;
  try {
    gs1 = gs1ForBatch(gtin: p.barcode, expiry: batch?.expiry, batch: batch?.batch, today: day);
  } on Gs1Exception {
    gs1 = null; // A batch number outside GS1's character set: no GS1 symbol.
  } on RangeError {
    gs1 = null; // An expiry outside GS1's century window.
  }
  return {
    ...p.fields(today: day),
    'name_ar': p.name,
    'price': p.priceText,
    if (batch != null) 'expiry': expiryDate(batch.expiry),
    if (batch?.batch != null) 'batch': batch!.batch!,
    'gs1': ?gs1,
  };
}

/// Creates a design from built-in template [templateId] with [record]
/// filled in (bindings kept) and returns its id, or null for an unknown id.
Future<String?> createPrefilled(
  WidgetRef ref,
  String templateId,
  Map<String, Object?> record, {
  String? name,
}) async {
  final t = builtInTemplate(templateId);
  if (t == null) return null;
  final doc = t.instantiate(id: const Uuid().v4(), name: name ?? t.nameAr);
  return ref.read(designServiceProvider).createDocument(MergeEngine.prefill(doc, record));
}

/// «اطبع بالقالب»: the product's default template (or one picked from the
/// gallery, then remembered), prefilled with the product and its newest
/// batch, opened on the print page.
Future<void> printWithTemplate(BuildContext context, WidgetRef ref, ProductRecord p) async {
  final l = AppLocalizations.of(context);
  var tid = p.defaultTemplateId;
  if (tid == null || builtInTemplate(tid) == null) {
    tid = await pickGalleryTemplate(context);
    if (tid == null) return;
    await ref.read(productRepositoryProvider).setDefaultTemplate(p.id, tid);
  }
  final batch = await ref.read(expiryRepositoryProvider).latestFor(p.id);
  final record = productLabelRecord(p, batch: batch, today: ref.read(expiryClockProvider)());
  final id = await createPrefilled(ref, tid, record, name: p.name);
  if (id == null || !context.mounted) return;
  ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(l.printWithTemplateDone)));
  context.go('/print/$id');
}
