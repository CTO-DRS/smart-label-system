# ADR 0020 — Android release key and an unsigned macOS build (v0.5.0)

**Status:** accepted. The keystore exists and the CI secrets are set; the
signed APK and the macOS build have **not** been built yet (builds are
deferred until all 0.5.0 chunks are done).

## Context
Up to 0.4.0 the release APK was signed with the Flutter debug key, which is
different on every build machine: Android refuses to update an app signed
with another key, and the key is not meant for distribution. Separately, some
shops use a Mac; Flutter can build a macOS app for free on GitHub's
`macos-latest` runners (free for public repositories).

## Decision — Android release key
1. One RSA 4096 key, valid 30 years, `CN=Smart Label System, O=CTO-DRS`,
   alias `smartlabel`, PKCS12 keystore. Generated locally with `keytool`.
2. **Never committed.** `.gitignore` ignores `*.jks`, `*.keystore` and
   `android/key.properties`. The owner keeps an offline backup of the
   keystore and its passwords; **losing it means no further updates can be
   installed over existing installs.**
3. GitHub Actions secrets (encrypted with the repository's public key,
   libsodium sealed box via PyNaCl): `ANDROID_KEYSTORE_BASE64`,
   `ANDROID_KEYSTORE_PASSWORD`, `ANDROID_KEY_PASSWORD`, `ANDROID_KEY_ALIAS`.
4. `app/android/app/build.gradle.kts` signs `release` with the release key
   when `SLS_KEYSTORE_PATH`, `SLS_KEYSTORE_PASSWORD`, `SLS_KEY_ALIAS`,
   `SLS_KEY_PASSWORD` are set (or `android/key.properties` exists with
   `storeFile`, `storePassword`, `keyAlias`, `keyPassword`), and **falls back
   to the debug key otherwise** (forks, local builds, pull requests without
   secrets).
5. CI decodes `ANDROID_KEYSTORE_BASE64` into `$RUNNER_TEMP` before the APK
   builds and passes the passwords as step environment variables only.

**One-time cost for users:** an APK of 0.4.0 or earlier is signed with a
debug key, so Android will refuse to install 0.5.0 over it («لم يتم تثبيت
التطبيق» / signatures do not match). Those users must **uninstall once**
(after exporting a backup) and install 0.5.0; later updates install normally.

## Decision — macOS (unsigned)
1. `app/macos/` created with `flutter create --platforms=macos`
   (`SmartLabel.app`, bundle id `com.ctodrs.slsApp`, macOS 12+, brand icon).
   Sandbox entitlements: network client (TCP printers, update check),
   user-selected files read/write, print, camera.
2. CI job «Build macOS (unsigned)» on `macos-latest`: `flutter build macos
   --release`, zip with `ditto`, SHA-256, artifact `sls-macos-unsigned`.
   The app carries only Xcode's ad-hoc signature: **not** signed with an
   Apple Developer ID and **not** notarised (needs a paid Apple account), so
   Gatekeeper asks the user to allow it (right-click → Open, or System
   Settings → Privacy & Security → Open Anyway).
3. Platform guards (already `Platform.isWindows` / `Platform.isAndroid`):
   on macOS only TCP raw printing and system printing through the PDF
   dialog of `package:printing` are offered; the Windows spooler/serial, and
   the Android-only USB, Bluetooth, print-framework, OCR, camera-scan and
   notification plugins are off. Drag-and-drop of files is enabled on macOS
   too. `test/v050f/platform_guard_test.dart` checks this on a non-Windows,
   non-Android host.

## Open checks
- **SIGN-1** First CI build with the secrets: `apksigner verify
  --print-certs` shows `CN=Smart Label System, O=CTO-DRS` and SHA-256
  `BC:71:00:E4:…:B7:88`.
- **SIGN-2** Install 0.5.0 over 0.4.0 on a phone: expect the signature
  error; uninstall, install, restore the backup.
- **MAC-1** CI macOS job green; the .app opens on a real Mac after
  «Open Anyway»; file open/save, TCP print and PDF print work.
- System printing on macOS goes through the PDF print dialog, not a raw
  driver path; label printers via CUPS are untested.

## Licences
Gradle/Android signing config: Apache-2.0 tooling. Flutter macOS embedding:
BSD-3-Clause. PyNaCl (Apache-2.0) used only on the maintainer's machine to
encrypt the secrets.
