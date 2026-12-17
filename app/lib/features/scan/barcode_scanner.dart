import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:sls_import/sls_import.dart';
import 'package:sls_integration/sls_integration.dart';

import '../../app/app_settings.dart';
import '../library/application/library_providers.dart';
import 'off_client.dart';
import 'scan_page.dart';

/// Reads a bar code with the camera. Android only (mobile_scanner with the
/// bundled ML Kit model: on-device, free, no key). Windows has no camera
/// flow: [available] is false and the UI shows manual entry only.
abstract class BarcodeScanner {
  bool get available;

  /// The code read, or `null` when the user closed the scanner.
  Future<String?> scan(BuildContext context);
}

class CameraBarcodeScanner implements BarcodeScanner {
  @override
  bool get available => Platform.isAndroid;

  @override
  Future<String?> scan(BuildContext context) => Navigator.of(
    context,
  ).push<String>(MaterialPageRoute(fullscreenDialog: true, builder: (_) => const ScanPage()));
}

/// Overridden in tests with a fake.
final barcodeScannerProvider = Provider<BarcodeScanner>((ref) => CameraBarcodeScanner());

/// What a scan found: the code, the library product with that code, and
/// (only when the user enabled it) the Open Food Facts name.
class ScanResult {
  const ScanResult(this.code, {this.product, this.off, this.offFailed = false});
  final String code;
  final ProductRecord? product;
  final OffProduct? off;
  final bool offFailed;
}

/// Scans, then looks the code up in the library; if it is not there and
/// the Open Food Facts setting is on, asks OFF for a name.
Future<ScanResult?> scanAndLookup(BuildContext context, WidgetRef ref) async {
  final code = await ref.read(barcodeScannerProvider).scan(context);
  if (code == null || code.trim().isEmpty) return null;
  return lookupCode(ref, code.trim());
}

Future<ScanResult> lookupCode(WidgetRef ref, String code) async {
  final p = await ref.read(productRepositoryProvider).byBarcode(code);
  if (p != null || !ref.read(appSettingsProvider).offLookup) return ScanResult(code, product: p);
  try {
    return ScanResult(code, off: await ref.read(offClientProvider).lookup(code));
  } on Object {
    return ScanResult(code, offFailed: true);
  }
}
