# sls_lan

Pure-Dart LAN print protocol for Smart Label System (v0.4.0, ADR 0013).

A Windows PC that has the printers runs `LanHost` (opt-in, off by default).
An Android phone pairs with a 6-digit PIN (typed, or read from the QR
payload `ip:port:pin`), receives a bearer token, lists the host's printers
and sends an already rendered 1-bit label to print.

- `pairing.dart`: PIN, QR payload, private-address check.
- `auth.dart`: token store, rate limiter, PIN lockout.
- `protocol.dart`: JSON schema (`LanPrinter`, `LanJob`, errors).
- `host.dart`: `dart:io` `HttpServer` (LAN addresses only).
- `client.dart`: `HttpClient` client.

No discovery (mDNS) in v0.4.0: the QR code or the typed address is enough.
