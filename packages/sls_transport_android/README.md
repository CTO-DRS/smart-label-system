# sls_transport_android

Android USB host transport for Smart Label System (Kotlin plugin): finds
printer-class (interface class 7) or Zebra (VID 0x0A5F) devices, requests the
USB permission and writes jobs with bulk OUT transfers. Needs an OTG-capable
device. Not verified on real printer hardware — see `docs/PHASE2_REPORT_AR.md`.

## Bluetooth Classic (SPP)
`BluetoothSpp.kt` lists paired devices (`getBondedDevices`), runs optional
classic discovery, and writes jobs to an RFCOMM socket for the Serial Port
Profile UUID `00001101-0000-1000-8000-00805F9B34FB` in chunks (default 512
bytes, 10 ms apart), with a connect/write watchdog timeout and one reconnect
when nothing was sent yet. Dart API: `listPairedBluetooth`,
`discoverBluetooth`, `AndroidBluetoothTransport`. Permissions follow
<https://developer.android.com/develop/connectivity/bluetooth/bt-permissions>
(see `AndroidManifest.xml`). BLE-only printers are not supported. Not verified
on a real printer — see ADR 0014.
