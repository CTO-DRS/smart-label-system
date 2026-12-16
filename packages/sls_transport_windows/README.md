# sls_transport_windows

Windows-only printer transports for Smart Label System:

- `WinspoolTransport` — RAW job through the Windows spooler (win32 FFI).
- `listWindowsPrinters()` — EnumPrinters level 4.
- `SerialTransport` — COM port (CreateFile/SetCommState/WriteFile).

Not verified on real printer hardware. See `docs/PHASE2_REPORT_AR.md`.
