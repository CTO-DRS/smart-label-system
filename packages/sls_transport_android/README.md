# sls_transport_android

Android USB host transport for Smart Label System (Kotlin plugin): finds
printer-class (interface class 7) or Zebra (VID 0x0A5F) devices, requests the
USB permission and writes jobs with bulk OUT transfers. Needs an OTG-capable
device. Not verified on real printer hardware — see `docs/PHASE2_REPORT_AR.md`.
