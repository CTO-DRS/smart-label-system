# ADR 0013 — LAN print host and photo-to-label OCR (v0.4.0)

**Status:** accepted (software). LAN pairing and tokens are superseded by ADR 0016 (trusted devices, per-request HMAC; a new PIN no longer signs phones out). Neither feature has been tried on real
hardware yet: no phone has printed through a real Windows PC, and OCR has
only run against a fake reader in tests. The Windows firewall prompt, Wi-Fi
client isolation and real ML Kit output are unverified.

## Context
Many shops have one Windows PC with the label printer on USB and staff who
work from phones. ADR 0012 gave the phone a library and a scanner, but a
phone could print only to a network (TCP) printer. Shops also have old
labels from suppliers and want them as designs without retyping. Both must
work offline and cost nothing.

## Decision — LAN print
1. **A pure-Dart protocol package, `sls_lan`.** HTTP/JSON on `dart:io`
   (`HttpServer`/`HttpClient`, no extra dependency). Endpoints:
   `GET /v1/info` (no token), `POST /v1/pair {pin, device}` → `{token}`,
   `GET /v1/printers` and `POST /v1/jobs` (both `Authorization: Bearer`).
   19 tests cover the PIN, the QR payload, address ranges, tokens, rate
   limits, lockout, job schema and a host↔client run over loopback.
2. **The PC is the host, off by default.** Settings → «مضيف طباعة»
   (Windows only). The switch and port (default 8787) are saved. When the
   switch is on, the host starts again at launch. The section shows a
   6-digit PIN (from `Random.secure`), the PC's LAN address, and a QR code
   whose payload is exactly `ip:port:pin`. It also shows «رمز جديد» (new
   PIN), the number of paired phones and a log of the last requests (who,
   design, printer, copies, error).
3. **Security.** The host only accepts peers in loopback or private ranges
   (127/8, 10/8, 172.16/12, 192.168/16, 169.254/16, ::1, fc00::/7,
   fe80::/10, and IPv4-mapped forms of these); anyone else gets 403. Pairing
   needs the PIN (constant-time compare). Five wrong PINs from one address
   lock it out for 5 minutes. Each address gets 60 requests per minute.
   Tokens are 32 random bytes, kept in memory only, and are revoked by a new
   PIN, by turning the host off, or by closing the app. Request bodies are
   capped at 4 MB. The traffic is plain HTTP on the LAN, so someone on the
   same network could read a label in transit. That is accepted for v0.4.0
   (labels are not secret; TLS would need certificates per PC). The
   settings note tells the user to allow private networks only when Windows
   Firewall asks.
4. **The phone renders; the PC prints.** «اطبع عبر الحاسوب» (Android, from
   the print screen, also when the phone has no printer of its own). The
   user scans the QR code with the existing scanner or types IP, port and
   PIN. The phone remembers the host and token (`lan.client_host`), so the
   next print needs no PIN. It lists the host's printers (name, dpi, head
   width), renders the merged design with `FlutterLabelRasterizer` at
   **that printer's dpi**, and sends a 1-bit bitmap
   (`((w+7)>>3)·h` bytes, base64) plus copies (1–100). Rendering on the
   phone keeps Arabic shaping, fonts and images exactly as previewed. The PC
   never needs the design's assets. A label wider than the head is refused
   before sending.
5. **The host prints through the existing pipeline.** `LanJobPrinter`
   turns the bitmap into a full-raster `PrintPlan` (a blank document of the
   received size with a `ReceivedRasterizer`). The planner therefore still
   applies the printer's media size, offsets, head width and memory checks.
   `encodeForPrinter` + `deliverJob` then send it through the same encoders
   (TSPL/ZPL/EPL2/CPCL/ESC-POS), transports and Windows driver path as a
   local print. LAN jobs are written to the audit log (`lan.job`,
   `lan.job.failed`), not to the design print history, because the design
   lives on the phone.
6. **No discovery.** mDNS is not free of native work on both platforms, and
   the QR code already carries the address. Discovery can come later.
7. **Android release manifest now declares `INTERNET`.** Only the
   debug/profile manifests had it. This also affected TCP printers and the
   Open Food Facts lookup in release APKs built before this change.

## Decision — OCR photo to label
1. **Arabic is not supported, and the app says so.** The official ML Kit
   Text Recognition v2 language list
   (<https://developers.google.com/ml-kit/vision/text-recognition/v2/languages>,
   checked 17 Dec 2026, page last updated 2024-07-10) lists Latin-script
   languages plus Chinese, Devanagari, Japanese and Korean. It has **no
   Arabic** in the supported, experimental or mapped lists. We therefore use
   the **Latin** model only (`TextRecognitionScript.latin`). The OCR screen
   opens with a notice: it reads Latin letters, digits and bar codes only,
   and Arabic text must be added in the editor. Nothing pretends to read
   Arabic.
2. **Packages.** `google_mlkit_text_recognition` 1.0.3 (MIT). On Android
   it bundles `com.google.mlkit:text-recognition:16.0.1` (Latin model,
   on-device, no Play Services, no network, no key, free; Google ML Kit
   terms apply to the model). `image_picker` 1.2.4 (BSD-3-Clause) takes or
   picks the photo. Bar codes in the same photo come from mobile_scanner's
   `analyzeImage` (bundled ML Kit, ADR 0012); if that fails there are just
   no codes.
3. **A pure mapping engine** (`mapOcrToLabel` in `sls_assistant`, 7
   tests). It keeps the photo's layout, scaled to fit the chosen label size
   inside a 1.5 mm margin. It sets each block's font size from its line
   height and draws multi-line blocks with `maxLines`. It names elements by
   product field: the largest text is `اسم`, the first price-like text
   (`SAR 5.50`, `5,50 $`) is `سعر`, codes are `باركود`. «املأ من منتج» and
   batch printing therefore work on the result. It drops noise, and drops
   the digits printed under a detected bar code. When no code was detected,
   printed digits with a valid GTIN check digit become an EAN-13/EAN-8/
   UPC-A element. A QR code becomes a square QR element. Data no supported
   symbology accepts is skipped and counted.
4. **Flow.** Home «+» → «من صورة» (Android only) → choose size (40×30,
   50×30, 58×40, 100×50, 100×150 mm) → «التقط صورة» / «من المعرض» → found
   counts, a preview and the list of elements → «افتح في المحرر للمراجعة»
   creates the design and opens the editor. The screen reminds the user to
   check every text before printing. On Windows the reader reports
   `available = false` and the entry is hidden.

## Consequences
- Tests use fakes and open no sockets in widget tests: `FakeLanClient`,
  `lanBindProvider` (no bind) and `FakeReader`. The real `HttpServer` is
  exercised in `sls_lan` over loopback only.
- The APK grows by the Latin text model (a few MB) on top of the bar code
  model.
- The phone must be on the same network as the PC. Guest Wi-Fi with client
  isolation will fail with «تعذّر الوصول إلى الحاسوب».
- LAN jobs always print as full raster (no native printer fonts), which is
  correct but slower on large labels than a hybrid local print.

## Hardware checks pending
- LAN-1 Windows Firewall prompt on first start; phone reaches the PC on a
  home/office router.
- LAN-2 A phone prints a 58×40 label with Arabic text through a USB TSPL
  printer on the PC; output matches the phone preview.
- LAN-3 Same through a Windows-driver printer (system driver path).
- LAN-4 Wrong-PIN lockout and «رمز جديد» sign the phone out as expected.
- OCR-1 A real English shelf tag photo gives sensible blocks and sizes.
- OCR-2 An EAN-13 in the same photo becomes a bar code element.
- OCR-3 A photo with Arabic text: Arabic is ignored, and the notice is
  clear to a shop user.
