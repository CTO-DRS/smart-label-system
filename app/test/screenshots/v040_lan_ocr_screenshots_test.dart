import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:sls_app/app/app.dart';
import 'package:sls_app/features/lan/application/lan_providers.dart';
import 'package:sls_app/features/ocr/photo_text_reader.dart';
import 'package:sls_lan/sls_lan.dart';

import '../golden/golden_support.dart';
import '../smart/smart_test_utils.dart';
import '../v040/lan_test.dart' show clientOverrides, hostOverrides, qr;
import '../v040/ocr_test.dart' show FakeReader, shelfTag;
import '../widgets/harness.dart';
import 'screenshots_test.dart' show dir, shoot;

/// v0.4.0 chunk 4 renders (LAN host, LAN client, OCR). Runs only with
/// SLS_SHOTS_DIR.
void main() {
  setUpAll(loadAppFonts);
  const phone = Size(412, 915), desk = Size(1440, 900);
  final skip = dir == null;

  testWidgets(
    'LAN print host (Windows settings)',
    (t) => shoot(
      t,
      'v040_lan_host',
      desk,
      path: '/settings',
      overrides: hostOverrides(),
      before: () async {
        final c = ProviderScope.containerOf(t.element(find.byType(SlsApp)));
        await t.ensureVisible(find.byKey(const Key('lan-host-switch')));
        await settle(t);
        await tapKey(t, 'lan-host-switch');
        final host = c.read(lanHostControllerProvider.notifier).host!;
        host.record(
          LanJobRecord(
            at: DateTime(2026, 12, 17, 20, 2),
            device: 'Android',
            printerName: 'Xprinter XP-365B',
            name: 'ملصق منتج 58×40',
            copies: 3,
          ),
        );
        host.record(
          LanJobRecord(
            at: DateTime(2026, 12, 17, 20, 6),
            device: 'Android',
            printerName: 'Xprinter XP-365B',
            name: 'سعر الرف 40×30',
            copies: 12,
            error: 'انتهى الورق',
          ),
        );
        await settle(t);
        await t.ensureVisible(find.byKey(const Key('lan-host-switch')));
        await settle(t);
      },
    ),
    skip: skip,
  );

  testWidgets(
    'LAN print client (Android)',
    (t) => shoot(
      t,
      'v040_lan_client',
      phone,
      path: '/lan-print/d1',
      overrides: clientOverrides(qr),
      before: () async {
        await tapKey(t, 'lan-scan');
        await tapKey(t, 'lan-send');
      },
    ),
    skip: skip,
  );

  testWidgets(
    'OCR photo to label (Android)',
    (t) => shoot(
      t,
      'v040_ocr',
      phone,
      path: '/ocr',
      overrides: [photoTextReaderProvider.overrideWithValue(FakeReader(shelfTag))],
      before: () async {
        await tapKey(t, 'ocr-gallery');
        await t.drag(find.byType(Scrollable).last, const Offset(0, 300));
        await settle(t);
      },
    ),
    skip: skip,
  );
}
