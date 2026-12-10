#!/usr/bin/env bash
set -euo pipefail

ROOT="$(cd "$(dirname "$0")/.." && pwd)"
cd "$ROOT"
bash scripts/validate_firebase_config.sh
if [[ ! -f app/web/maps_key.js ]]; then
  printf 'window.GOOGLE_MAPS_API_KEY = "";\n' > app/web/maps_key.js
fi
(cd "$ROOT/app" && flutter pub get)
(cd "$ROOT/app" && dart run build_runner build --delete-conflicting-outputs)
