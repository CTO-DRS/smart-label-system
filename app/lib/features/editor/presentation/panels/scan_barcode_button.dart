import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:sls_assistant/sls_assistant.dart';
import 'package:sls_core/sls_core.dart';
import 'package:sls_layout/sls_layout.dart';

import '../../../../shared/l10n/gen/app_localizations.dart';
import '../../../scan/barcode_scanner.dart';
import '../../application/editor_controller.dart';

/// «امسح الباركود» under a bar code's data field (Android only; on Windows
/// the data field itself is the manual entry). A code found in the library
/// fills the whole design from that product.
class ScanBarcodeButton extends ConsumerWidget {
  const ScanBarcodeButton({super.key, required this.element, required this.ctrl});
  final BarcodeElement element;
  final EditorController ctrl;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    if (!ref.watch(barcodeScannerProvider).available) return const SizedBox.shrink();
    final l = AppLocalizations.of(context);
    return Align(
      alignment: AlignmentDirectional.centerStart,
      child: TextButton.icon(
        key: Key('scan-${element.id}'),
        icon: const Icon(Icons.qr_code_scanner_rounded),
        label: Text(l.scanBarcode),
        onPressed: () async {
          final messenger = ScaffoldMessenger.of(context);
          final r = await scanAndLookup(context, ref);
          if (r == null) return;
          final doc = ctrl.engine.document;
          if (r.product != null) {
            final values = {...r.product!.fields(today: DateTime.now()), 'barcode': r.code};
            final filled = fillFromProduct(doc, values);
            final withCode = barcodeDataError(element.symbology, r.code) == null
                ? filled.copyWith(
                    elements: [
                      for (final e in filled.elements)
                        e.id == element.id ? (e as BarcodeElement).copyWith(data: r.code) : e,
                    ],
                  )
                : filled;
            ctrl.replaceDocument(withCode);
            messenger.showSnackBar(SnackBar(content: Text(l.scanFoundInLibrary(r.product!.name))));
            return;
          }
          if (barcodeDataError(element.symbology, r.code) != null) {
            messenger.showSnackBar(SnackBar(content: Text(l.invalidBarcode)));
            return;
          }
          ctrl.run(UpdateElements([element.copyWith(data: r.code)]));
          if (r.off != null) {
            messenger.showSnackBar(SnackBar(content: Text(l.offFound(r.off!.displayName))));
          }
        },
      ),
    );
  }
}
