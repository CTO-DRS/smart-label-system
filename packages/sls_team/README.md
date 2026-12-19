# sls_team

Pure-Dart engines for v0.5.0 chunk E (ADR 0018): optional local user roles
(مدير / مشرف / مشغّل) with salted PBKDF2-HMAC-SHA256 PINs, lockout and a
one-time recovery code; the permissions matrix; the print approval policy;
the audit CSV writer; and the sync engine (last-writer-wins per record with
tombstones, ledger, folder bundle). No Flutter, no I/O.

PBKDF2 is implemented here on `package:crypto`'s HMAC-SHA256 (BSD-3-Clause)
and checked against the RFC 7914 §11 vectors.
