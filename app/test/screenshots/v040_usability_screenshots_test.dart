import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:sls_app/app/app.dart';
import 'package:sls_app/app/router.dart';
import 'package:sls_app/data/db/database.dart';
import 'package:sls_app/data/repositories/settings_repository.dart';
import 'package:sls_app/features/scan/barcode_scanner.dart';
import 'package:sls_app/features/scan/scan_page.dart';
import 'package:sls_core/sls_core.dart';
import 'package:sls_import/sls_import.dart';

import '../golden/golden_support.dart';
import '../v040/v040_utils.dart';
import '../widgets/harness.dart';
import 'screenshots_test.dart' show dir, shoot;

/// v0.4.0 chunk 3 renders (palette, library, scan, recovery). Runs only
/// with SLS_SHOTS_DIR.
void main() {
  setUpAll(loadAppFonts);
  const phone = Size(412, 915), desk = Size(1440, 900);
  final skip = dir == null;

  Future<void> seedProducts(AppDatabase db) async {
    final repo = products(db);
    for (final p in const [
      ProductRecord(name: 'حليب طازج كامل الدسم', barcode: milkCode, priceMinor: 550, sku: 'M-1'),
      ProductRecord(name: 'خبز بر', priceMinor: 200, sku: 'B-2', unit: 'رغيف', expiryDays: 3),
      ProductRecord(name: 'تمر سكري', barcode: '4006381333931', priceMinor: 1875, sku: 'D-3'),
      ProductRecord(name: 'أرز بسمتي فاخر ٥ كغ', priceMinor: 4250, sku: 'R-5', unit: 'كيس'),
      ProductRecord(name: 'زيت زيتون بكر', priceMinor: 3100, sku: 'O-1', expiryDays: 365),
    ]) {
      await repo.save(p);
    }
  }

  testWidgets(
    'command palette',
    (t) => shoot(
      t,
      'v040_palette',
      desk,
      seedMore: seedProducts,
      before: () async {
        await ctrl(t, LogicalKeyboardKey.keyK);
        await t.enterText(find.byKey(const Key('palette-input')), 'حليب');
        await settle(t, 4);
      },
    ),
    skip: skip,
  );

  testWidgets(
    'product library',
    (t) async {
      debugDisableShadows = false; // real FAB shadow instead of the test outline
      try {
        await shoot(t, 'v040_library', phone, path: Routes.library, seedMore: seedProducts);
      } finally {
        debugDisableShadows = true;
      }
    },
    skip: skip,
  );

  testWidgets(
    'scanner screen (fake camera)',
    (t) => shoot(
      t,
      'v040_scan',
      phone,
      overrides: [barcodeScannerProvider.overrideWithValue(FakeScanner(milkCode))],
      before: () async {
        final router = ProviderScope.containerOf(
          t.element(find.byType(SlsApp)),
        ).read(routerProvider);
        router.routerDelegate.navigatorKey.currentState!.push(
          MaterialPageRoute<String>(
            fullscreenDialog: true,
            builder: (_) => const ScanPage(preview: _FakeCamera()),
          ),
        );
        await settle(t);
      },
    ),
    skip: skip,
  );

  testWidgets(
    'recovery banner',
    (t) => shoot(
      t,
      'v040_recovery',
      phone,
      seedMore: (db) async {
        final d1 = (await designs(db).load('d1'))!;
        final edited = d1.copyWith(elements: [...d1.elements.reversed]);
        await SettingsRepository(db).write(SettingsRepository.recovery, {
          'json': const DocumentCodec().encode(edited),
          'at': DateTime.utc(2026, 12, 17, 15, 42).toIso8601String(),
        });
      },
    ),
    skip: skip,
  );
}

/// Stands in for the camera: a product box with a bar code, slightly dark.
class _FakeCamera extends StatelessWidget {
  const _FakeCamera();
  @override
  Widget build(BuildContext context) => DecoratedBox(
    decoration: const BoxDecoration(
      gradient: LinearGradient(
        begin: Alignment.topCenter,
        end: Alignment.bottomCenter,
        colors: [Color(0xFF3A3A38), Color(0xFF1C1C1B)],
      ),
    ),
    child: Center(
      child: Container(
        width: 260,
        height: 150,
        padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 16),
        decoration: BoxDecoration(
          color: const Color(0xFFEDEAE3),
          borderRadius: BorderRadius.circular(6),
        ),
        child: const CustomPaint(painter: _BarsPainter()),
      ),
    ),
  );
}

class _BarsPainter extends CustomPainter {
  const _BarsPainter();
  @override
  void paint(Canvas canvas, Size size) {
    final p = Paint()..color = const Color(0xFF111111);
    const pattern = [2, 1, 1, 3, 2, 1, 1, 2, 3, 1, 1, 1, 2, 2, 1, 3, 1, 1, 2, 1, 3, 2, 1, 1];
    final unit = size.width / pattern.fold<int>(0, (a, b) => a + b + 1);
    var x = 0.0;
    for (final w in pattern) {
      canvas.drawRect(Rect.fromLTWH(x, 0, w * unit, size.height * 0.82), p);
      x += (w + 1) * unit;
    }
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}
