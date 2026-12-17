#!/usr/bin/env bash
# Runs analysis and every test suite of the monorepo. Exit code != 0 on failure.
set -euo pipefail
cd "$(dirname "$0")/.."
flutter pub get
flutter analyze
for p in sls_core sls_layout sls_printing sls_integration sls_import sls_assistant sls_lan sls_transport_windows; do
  echo "== dart test packages/$p"
  (cd "packages/$p" && dart test)
done
echo "== flutter test packages/sls_transport_android"
(cd packages/sls_transport_android && flutter test)
echo "== flutter test app"
(cd app && flutter test)
