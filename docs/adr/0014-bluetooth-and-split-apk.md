# ADR 0014 — Bluetooth Classic (SPP) printers on Android and split APKs (v0.5.0)

**Status:** accepted (software). Nothing here has run on a real phone or
printer: the Kotlin transport is compile-checked and built by CI, and the Dart
side is tested against a fake method channel only. Hardware checklist BT-1…BT-12
is in [`PRINTER_SUPPORT_AR.md`](../printing/PRINTER_SUPPORT_AR.md).

## Context
- Many cheap receipt (ESC/POS) and some label (TSPL) printers sold in shops
  connect to phones over **Bluetooth Classic with the Serial Port Profile**.
  v0.4.0 reached printers from Android only by USB OTG, TCP or the system
  print service.
- The v0.4.0 APK was **117 MB** (122,809,835 bytes): it carried the native
  libraries (ML Kit text recognition and barcode scanning, Flutter engine,
  sqlite) for three ABIs.

## Decision — Bluetooth
1. **Own Kotlin transport, no third-party package.** `BluetoothSpp.kt` in the
   existing `sls_transport_android` plugin (same method channel, `bt*`
   methods). It uses only the Android SDK:
   `BluetoothAdapter.getBondedDevices()` for paired devices, classic
   discovery (`startDiscovery`, `ACTION_FOUND`) on request, and
   `BluetoothDevice.createRfcommSocketToServiceRecord` with the SPP UUID
   `00001101-0000-1000-8000-00805F9B34FB` (insecure RFCOMM as a second try).
   Discovery is cancelled before connecting, as the Android connect guide
   advises. A small own transport keeps the dependency surface and licences
   unchanged and fits the existing `PrinterTransport` interface.
2. **Permissions** follow
   <https://developer.android.com/develop/connectivity/bluetooth/bt-permissions>
   (checked 17 Dec 2026, page updated 2026-12-16), declared in the plugin
   manifest and merged into the app:
   - `BLUETOOTH` and `BLUETOOTH_ADMIN` with `maxSdkVersion="30"` (legacy);
   - `BLUETOOTH_CONNECT` (paired devices, connect) and `BLUETOOTH_SCAN`
     with `usesPermissionFlags="neverForLocation"` (discovery). Both are
     runtime permissions on Android 12+ and are requested from the plugin
     (`ActivityAware` + `RequestPermissionsResultListener`) right before use;
   - `ACCESS_FINE_LOCATION` with `maxSdkVersion="30"`, requested only for
     discovery on Android 8–11, where scans need location;
   - `uses-feature android.hardware.bluetooth required="false"`.
3. **Writes.** Jobs are written in chunks (default 512 bytes, 10 ms apart)
   with a watchdog that closes the socket if a connect or a chunk does not
   finish within the timeout (default 10 s). These numbers are conservative
   guesses, **not measurements**; BT-7 checks them. A stale connection is
   reconnected **once, and only when no byte was sent**. A write that failed
   midway is reported and never resent, because resending part of a raster
   job would print garbage or a duplicate.
4. **Detection by device name, always low.** `DetectionTable.forBluetooth`
   matches `bluetoothNameRules` in `detection.json`, then the driver-name
   rules at half confidence (system-driver rules skipped: SPP carries raw
   bytes), then `bluetoothFallback` (ESC/POS, 0.2). The loader rejects any
   Bluetooth rule ≥ 0.5 or with `systemDriver`. Each rule lists its sources:
   - `InnerPrinter` → Sunmi built-in printer, a virtual always-paired SPP
     device taking Sunmi ESC/POS (Sunmi printer developer docs,
     <https://file.cdn.sunmi.com/SUNMIDOCS/SunmiPrinter-Developer-Docs-1-1.pdf>);
   - `MTP-II*`, `MPT-II*`, `MTP-2*`, `PT-210*`, `PT210*` → 58 mm ESC/POS
     portable printers (Hanin MPT-II manual
     <https://megapos.com.ua/download/MPT-II_UM_v1.2.pdf>; GOOJPRT PT-210
     pairing as MTP-II
     <https://parzibyte.me/blog/posts/conectar-impresora-pt-210-mtp-ii-android/>,
     <https://www.food-connect.fr/en/printers/goojprt-pt-210>);
   - `Printer001` → a factory default Bluetooth name of POS-58/80 receipt
     printers (<https://texnognosia.gr/n260h/n260hpdf14>), 0.3;
   - `BlueTooth Printer*` → generic name of many cheap thermal printers
     (<https://rollansoft.com/easy-thermal-print/en/guides/connect-bluetooth-thermal-printer-android>), 0.25.
   No printer capability is inferred beyond the language; confidences are
   the project's judgement.
5. **UI.** The add-printer page gets a Bluetooth section on Android: paired
   devices with suggestions, «ابحث عن أجهزة قريبة», clear messages when
   Bluetooth is off, denied or missing, and a count of hidden BLE-only
   devices. Picking one goes through the existing preset and *Test & confirm*
   steps; only "yes" marks the printer verified. `TransportKind.bluetooth`
   (param `btAddress`) is appended to the enum, which is stored by name, so
   no schema migration is needed. The manual printer form gets the
   Bluetooth transport and a paired-device picker.
6. **BLE-only printers are out of scope.** They have no RFCOMM/SPP; each
   vendor uses its own GATT service and protocol. They are filtered out
   (`type == DEVICE_TYPE_LE`) and counted on screen. Windows Bluetooth is
   not added; a paired printer's virtual COM port may work through the
   existing serial transport (untested).

## Decision — split APKs
1. CI builds the universal APK and `flutter build apk --split-per-abi`
   (arm64-v8a, armeabi-v7a, x86_64), uploads the per-ABI APKs with a
   `SHA256SUMS.txt` as artifact `sls-android-apk-split` and the universal
   one as `sls-android-apk-universal`, and writes a size table to the job
   summary. Measured on CI run 50128760881 (before the Bluetooth code):
   arm64-v8a 45,770,999 B; armeabi-v7a 38,134,639 B; x86_64 48,949,487 B;
   universal 122,809,835 B.
2. Releases attach the three per-ABI APKs, the Windows Setup exe and one
   combined `SHA256SUMS.txt` (`work/release.py --run RUN_ID`); no zip. The
   release notes tell users to take **arm64-v8a** unless their phone is
   32-bit or an emulator.

## Consequences
- Downloads for most users drop from ~117 MiB to ~44 MiB.
- The split APKs have ABI-specific `versionCode`s (Flutter's per-ABI
  offsets); installing a different ABI's APK over another is not expected.
- The app now asks for "Nearby devices" (Android 12+) when the user opens
  Bluetooth printing, and for location only when searching on Android 8–11.
- Chunk size, delay and timeouts, reconnect behaviour, pairing prompts and
  real printer output are unverified until BT-1…BT-12 are run.
