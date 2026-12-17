import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:sls_app/features/printing/application/bluetooth_discovery.dart';
import 'package:sls_app/features/printing/application/printer_discovery.dart';

import '../golden/golden_support.dart';
import '../printing/fakes.dart';
import '../v050/bluetooth_add_printer_test.dart' show FakeBluetoothScanner, sampleNearby, samplePaired;
import '../widgets/harness.dart';
import 'screenshots_test.dart' show dir, shoot;

/// v0.5.0 chunk A render: add printer with the Bluetooth source (Android
/// phone, Arabic). Runs only with SLS_SHOTS_DIR.
void main() {
  setUpAll(loadAppFonts);
  const phone = Size(412, 1400);

  testWidgets(
    'Add printer: Bluetooth (Android)',
    (t) => shoot(
      t,
      'v050_bluetooth',
      phone,
      path: '/printers/add',
      overrides: [
        printerScannerProvider.overrideWithValue(const FakeScanner([])),
        bluetoothScannerProvider.overrideWithValue(
          FakeBluetoothScanner(pairedScan: samplePaired, nearbyScan: sampleNearby),
        ),
      ],
      before: () async {
        await settle(t);
        await t.ensureVisible(find.byKey(const Key('bt-search')));
        await settle(t);
        await t.tap(find.byKey(const Key('bt-search')));
        await settle(t);
        await t.ensureVisible(find.byKey(const Key('bt-section')));
        await settle(t);
      },
    ),
    skip: dir == null,
  );
}
