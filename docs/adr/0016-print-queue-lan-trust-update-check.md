# ADR 0016 — Print queue, trusted LAN phones, opt-in update check (v0.5.0)

**Status:** accepted (software). Nothing here has run against a real printer,
a real phone/PC pair or the live GitHub API from inside the app: the queue is
tested with fake transports (including a 10 000-row × 20 KB streaming test),
LAN trust over loopback, the update check with fake HTTP.

## Context
- Batch printing (ADR 0008) sent a planned batch in one go and capped it at
  10 000 labels. A dropped Bluetooth/USB/TCP connection lost the batch's
  progress, and nothing stopped the user from printing the first labels twice.
- LAN pairing (ADR 0013) kept bearer tokens in memory only: every PC restart
  or new PIN signed every phone out, and the phone stored its token in the
  settings table in plain text. Each request carried the token in clear HTTP.
- Users had no way to learn that a new build exists.

## Decision — print queue «طابور الطباعة»
1. **Engine in `sls_printing` (pure Dart).** `QueueEngine` holds jobs with
   states `pending / printing / paused / done / failed / cancelled`, one FIFO
   per printer (printers run side by side). A job is *units* (data rows) sent
   in chunks (default 50). The queue is saved after every state change and
   chunk (`JsonFileQueueStore`: temp file + rename, so a crash keeps the
   previous file); jobs carry only a spec (design id, data source, range,
   copies), never label data.
2. **Streaming.** A `QueueChunkSource` builds one chunk at a time; the app's
   `BatchQueueSource` merges, plans (Phase 2 planner), renders and encodes
   only that chunk's rows. The 10k test measures one chunk alive at a time and
   RSS growth far below the 200 MB the labels would take. `$seq` continues
   across chunks (`BatchOptions.sequenceStart`), also after a restart (earlier
   rows are re-planned without rendering, 500 at a time). The direct-print
   10 000-label cap does not apply to queued jobs.
3. **No silent reprint.** `sentUnits` grows only after a chunk was handed over
   completely. What a failed chunk sent comes from the transport:
   `TransportException.bytesSent` (new, optional). The Bluetooth and USB
   plugins already report bytes sent in `PlatformException.details`; a failed
   `open` sent nothing. `0` → retry is safe («أكمل من الصف N»); unknown or
   partial → the chunk is *in doubt*: the job stops in `failed` with
   `uncertain = {from, count, labels}` and `retry` is refused until the user
   answers in Arabic «هل طُبعت هذه الملصقات؟»: none printed (resend), all
   printed (continue after), or some (continue from a row they type). A job
   saved as `printing` with a chunk in flight (app killed mid-send) reloads
   the same way; one saved between chunks reloads as `paused`. OS-driver
   (system) printers always count as unknown on failure, since the spooler may
   hold some pages.
4. **Pause / cancel** take effect after the chunk in flight (bytes already on
   the wire cannot be recalled). **ETA** = mean time per row over the last
   8 chunks × rows left, shown as «الوقت المتبقي (تقدير)».
5. **UI.** Batch page «إلى الطابور» (any number of rows), `/printers/queue`
   grouped by printer, a badge with unfinished jobs on «الطابعات» (rail and
   phone bar) and a queue button on the printers page.

## Decision — LAN trust (protocol 2)
1. **Persistent pairing.** A correct PIN now returns `{deviceId, secret}`
   (32 random bytes). The PC's `DeviceRegistry` survives restarts and a new
   PIN; Settings → «مضيف طباعة» lists «الأجهزة الموثوقة» with «إلغاء الثقة»
   (one or all). Names and dates go in the settings table; each secret goes
   in the **OS key store** with `flutter_secure_storage` 11.2.0
   (BSD-3-Clause, <https://github.com/juliansteenbakker/flutter_secure_storage/blob/develop/LICENSE>,
   checked 18 Dec 2026): on Android, RSA-OAEP-wrapped AES-GCM keys in the
   Android Keystore (plugin default since 10.0, min SDK 23; the app's is 26);
   on Windows the plugin's Windows implementation (it needs the C++ ATL
   libraries at build time, per its README). The phone keeps its device id in
   settings and its secret in the key store. A v0.4.0 phone (bearer token in
   settings) is told to update (`old_client`) and pairs again.
2. **Per-request HMAC.** Every later request carries `x-sls-device`,
   `x-sls-time`, `x-sls-nonce` and `x-sls-signature =
   HMAC-SHA256(secret, METHOD\npath\ntime\nnonce\nsha256(body))`
   (`package:crypto`, already a dependency). The host accepts ±5 minutes of
   clock difference, refuses a nonce seen in that window (replay), compares in
   constant time, and binds the body, so a changed job is refused.
3. **PIN attempts.** Unchanged 5 wrong PINs per address → 5-minute lock; new:
   20 wrong PINs from *any* address within 10 minutes stop all pairing for
   that window (addresses are cheap to change on a LAN). That is at most
   ~2 880 guesses a day against 10⁶ PINs.
4. **TLS: not in this release.** A free pure-Dart path exists (key and
   self-signed certificate via `pointycastle`/`basic_utils`, served with
   `HttpServer.bindSecure` and pinned on the phone through
   `badCertificateCallback` + a SHA-256 fingerprint shown on both screens).
   It was left out for v0.5.0 because it adds two crypto dependencies, a
   certificate lifecycle (storage, rotation, re-pinning on every phone) and
   Windows/Android TLS behaviour we cannot test without hardware. What remains
   exposed: someone on the same Wi-Fi can **read** labels in transit and can
   capture the secret **during pairing** (the PIN and the answer are plain
   HTTP once). After pairing they cannot forge, replay or alter jobs without
   the secret. The settings say the link is not encrypted and is for the
   shop's private network. Revisit with TLS pinning if LAN printing is used
   on shared networks.

## Decision — update check «التحديثات»
1. **Off by default.** When on, the app calls
   `GET https://api.github.com/repos/CTO-DRS/smart-label-system/releases?per_page=10`
   at launch **at most once a day** (the attempt time is saved even when
   offline), plus «تحقّق الآن». `/releases/latest` is not used because it
   returns "the most recent non-prerelease, non-draft release"
   (<https://docs.github.com/en/rest/releases/releases#get-the-latest-release>,
   read 18 Dec 2026) and every release of this project is a pre-release.
   Unauthenticated, no key; GitHub's public rate limit is far above one call a
   day.
2. **Pick.** Drafts are skipped; tags are compared as semver (a pre-release
   sorts before its release). The file is chosen for this install:
   `SmartLabel-arm64-v8a.apk` / `-armeabi-v7a` / `-x86_64` from
   `dart:ffi Abi.current()`, `SmartLabel-Setup-*.exe` on Windows, the
   universal or plain APK for older releases, else the release page.
3. **Never installs.** The card shows the version, the release notes (Arabic,
   Markdown marks stripped), the size and «تنزيل» which opens the link in the
   browser (`url_launcher` 6.3.3, BSD-3-Clause; Android `<queries>` for
   `https` VIEW). The user installs the file and can check it against
   `SHA256SUMS.txt`. Offline, rate-limited or malformed answers show «تعذّر
   التحقق الآن» and never throw.

## Also fixed
- The editor's first-run coach card sat above the navigator and covered
  bottom sheets (e.g. «طبّق المقاس»). A `PopupWatch` navigator observer now
  hides it while any sheet, dialog or menu is open.

## Consequences
- Two new plugins (secure storage, url_launcher), both BSD-3-Clause and free;
  APK sizes in the release notes are measured by CI.
- LAN protocol 2 is not compatible with v0.4.0 phones (they must update).
- Queue jobs are not written to the print history table (`print_jobs`); the
  queue screen is their record until cleared.

## Hardware checks pending
- Q-1 A 2 000-row batch on a real printer through the queue; pause/resume
  mid-way prints each row once.
- Q-2 Pull the USB/Bluetooth link mid-chunk: the queue asks, and each answer
  continues as described.
- Q-3 Kill the app mid-send; on reopen the job asks instead of resending.
- LAN-5 Pair once, restart the PC, print again without the PIN; revoke and
  see the phone asked for the PIN.
- LAN-6 Windows build with `flutter_secure_storage` on a clean PC (key store
  read/write) and Android key store after an app update.
- UPD-1 With the switch on and a newer pre-release published, the card shows
  the right file on an arm64 phone and on Windows.
