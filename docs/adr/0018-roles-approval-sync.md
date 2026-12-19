# ADR 0018 — Optional user roles, print approval, sync between devices (v0.5.0)

**Status:** accepted (software). Tested with in-memory databases, fake
transports and loopback HTTP only. No two real devices have synced, no shared
network folder or USB stick has been used, and no real phone has signed in to
a real PC for sync.

## Context
Shops with several staff on one PC (or a PC and phones) asked who printed
what, wanted cashiers to print without changing designs or settings, wanted
big batches checked by a supervisor, and wanted the product library and
templates the same on every device. Everything must stay offline and free.

## Decision — roles (pure engines in `sls_team`)
1. **Off by default.** Single-user mode is unchanged: no PIN, everything
   allowed, audit actor `local_user`. Settings → «المستخدمون والمزامنة» →
   «المستخدمون والصلاحيات» → «فعّل الأدوار» creates the first admin.
2. **Roles:** مدير (admin), مشرف (supervisor), مشغّل (operator). The
   permissions matrix (`Permissions.matrix`, one table used by the router
   guard, the UI and the tests):

   | Permission | admin | supervisor | operator |
   |---|---|---|---|
   | edit templates/designs | ✓ | ✓ | — |
   | edit library/data | ✓ | ✓ | — |
   | print (subject to approval) | ✓ | ✓ | ✓ |
   | approve prints | ✓ | ✓ | — |
   | settings, LAN host, sync | ✓ | — | — |
   | printers | ✓ | ✓ | — |
   | users | ✓ | — | — |
   | audit log | ✓ | ✓ | — |

   The router redirects a route that needs a missing permission to «تبديل
   المستخدم» with an Arabic note naming the permission. Reading the library,
   designs list, printers list and queue stays open to anyone signed in.
3. **PINs:** 4–8 digits; all-same and straight runs (0000, 1234, 9876) are
   refused. Stored as **PBKDF2-HMAC-SHA256, 16-byte random salt, 32-byte
   key, 100 000 iterations** (stored per hash so it can be raised later).
   PBKDF2 is ~25 lines on `package:crypto`'s HMAC (BSD-3-Clause, already a
   dependency) and checked against the RFC 7914 §11 vectors; no new package
   (`cryptography` is not a dependency). The app hashes in an isolate.
   Comparison is constant-time. The PIN itself is never stored or logged.
4. **Lockout:** 5 wrong PINs lock that user for 5 minutes; each further lock
   doubles, up to 1 hour; a right PIN resets it. Recovery-code guesses use the
   same lockout. Locks are saved, so restarting the app does not reset them.
5. **Recovery (no back door):** turning roles on shows a **one-time recovery
   code** (16 Crockford base-32 characters, 80 random bits, `XXXX-XXXX-…`)
   once; only its PBKDF2 hash is kept. «نسيت رمز المدير؟» takes the code and a
   new PIN, resets the first admin, and shows a new code (each works once).
   Admins can issue a new code (the old one stops working). Without the code
   the only way back is to delete the app's data (or restore a backup). There
   is no master PIN, no hidden key and no developer reset.
6. **Where it lives:** `team.directory` (users, hashes, lock state) and
   `team.approval` in the settings table, read before the first frame.
   `team.` keys never sync. A full backup (`.slbackup`) contains the settings
   table and therefore the hashes; restoring it restores those users.
7. **Honest limit:** this guards the app's screens, not the files. Someone
   with access to the Windows account or a rooted phone can copy or edit the
   database. A 4–8 digit PIN can be brute-forced offline from a copied hash
   (10⁸ candidates at most); the iteration count only slows that down.

## Decision — audit log «سجل التدقيق»
- The existing append-only `audit_log` (SQLite triggers forbid update and
  delete) now names the signed-in user as actor (`AuditActor`). Print rows now
  carry design id and name, records and copies; queued jobs log
  `print.queued`, `print.queue_done/failed` (actor = who queued),
  `print.approved/rejected` (approver in details); sign-in successes and
  failures, user changes and syncs are logged too.
- Screen: Settings or the user menu → «سجل التدقيق», «الطباعة فقط»/«كل
  الأحداث», «تصدير CSV»: RFC 4180, UTF-8 BOM for Excel, UTC times, cells
  starting with `= + - @` prefixed with `'` (CSV injection).

## Decision — print approval
1. `ApprovalPolicy` (pure): off by default; when on, an **operator's** job
   needs approval if it prints more than N labels or uses a selected design.
   Supervisors and admins never wait.
2. **Direct print** (print page, batch print, print via PC): a dialog asks
   a supervisor or admin to pick their name and type their PIN **on the same
   device**; cancelling sends nothing.
3. **Queue:** the batch «إلى الطابور» sends such a job in the new state
   `awaitingApproval` (`QueueEngine.approve/reject`, `requestedBy`,
   `approvedBy`, saved, survives restarts, never sent before approval, does
   not block other jobs on that printer). The queue screen shows «بانتظار
   الموافقة» with «وافق»/«ارفض»; a signed-in supervisor/admin decides at
   once, anyone else is asked for an approver's PIN.
4. **Approval from another device over LAN: not in this release.** Protocol
   2 authenticates *devices*, not *people*; approving from a phone would need
   the approver's PIN hash on that phone or a PIN sent over unencrypted HTTP.
   Same-device approval only; documented in the app.

## Decision — sync between devices
1. **What syncs:** designs/templates, library products, product batches,
   and four general settings (theme, units, grid, snap). **Never:** users,
   PIN hashes, recovery code, LAN pairing (`lan.*`, key-store secrets),
   printers, data sources, print history, audit log, product pictures,
   `sync.*`. A hard deny pattern (`team.`, `lan.`, `sync.`, secret, token,
   pin, password, key store, credential, recovery) wins over the allow list,
   and received records pass the same filter.
2. **Conflict policy (pure `mergeRecords`, `SyncLedger`):** last writer wins
   per record. Each record carries `version` (grows by one on every change,
   continuing from the highest version seen), `updatedAt` (UTC) and
   `deviceId`; order = version, then updatedAt, then deviceId, then content
   hash, so every device picks the same winner. Two edits from the same
   version are reported as conflicts («تعارض حُلّ بآخر تعديل») and resolved by
   that order. Deletes are **tombstones** (version bump, no data) and spread
   like edits; a later edit can bring a record back on purpose. Tombstones
   are kept 180 days (a device offline longer could resurrect a deleted
   record). Merging the same data again changes nothing (tested).
3. **No schema change:** the tables have no sync columns. The ledger
   (`sync.ledger` in settings) remembers each record's content hash; a
   changed hash means a local edit (new version stamped with this device).
   Remote winners are recorded with the sender's stamp after writing.
4. **Folder/USB sync** (offline): `sls-<deviceId>.slsync` JSON with a SHA-256
   over the canonical records; each device writes its own file (temp + rename)
   into a shared folder and merges the others («زامن الآن», desktop folder
   picker), or exports/imports a single file (Android). Files are **not
   signed**: anyone who can write to the folder can add designs/products, so
   the sync screen needs the settings permission (admin) and says to import
   only your own devices' files. Bad files are skipped and named.
5. **LAN sync:** `POST /v1/sync` on the PC host (protocol 2, same per-request
   HMAC, nonce and clock checks as jobs, 4 MB body limit); refused with
   `sync_off` unless the PC turns on «اسمح بالمزامنة من الأجهزة الموثوقة»
   (off by default). The phone sends its records; the PC merges, answers with
   what the phone lacks, and the phone merges that. Writes on the PC are
   audited as `lan:<device name>`. **No TLS** (ADR 0016): content is readable
   on the Wi-Fi; the UI says so.

## Consequences
- New pure package `sls_team` (26 tests) and CI runs it. `sls_printing` +2
  queue tests, `sls_lan` +1 loopback sync test, app +10 tests (`test/v050e`).
- Larger libraries than 4 MB of JSON cannot sync over LAN in one request;
  use the folder/file sync.
- Product pictures and design images (assets) do not travel; a synced design
  with an image shows it missing until the image is added on that device.

## Hardware / field checks pending
- ROLE-1 Windows: turn roles on, restart, sign in; operator cannot open the
  editor or settings; lockout after 5 wrong PINs survives a restart.
- ROLE-2 Recovery code on a real install; the old code is refused after use.
- APR-1 Operator batch over the limit waits in the queue; supervisor approves
  on the same PC; the printer prints each label once.
- SYNC-1 Two Windows PCs with a shared network folder: edit on both, sync,
  same result; delete spreads.
- SYNC-2 USB stick between a PC and an Android phone (export/import file).
- SYNC-3 Phone ↔ PC over LAN with «اسمح بالمزامنة» on and off.
