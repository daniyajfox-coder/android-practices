#!/usr/bin/env bash
set -euo pipefail

ROOT="$(cd "$(dirname "$0")/.." && pwd)"
bash "$ROOT/scripts/prepare.sh"
web_args=()
mobile_args=()
if [[ -n "${GOOGLE_MAPS_API_KEY:-}" ]]; then
  bash "$ROOT/scripts/configure_maps_key.sh"
  web_args+=(--dart-define=GOOGLE_MAPS_ENABLED=true)
  mobile_args+=(--dart-define=GOOGLE_MAPS_ENABLED=true)
fi
if [[ "${FIREBASE_ENABLED:-false}" == "true" ]]; then
  mobile_args+=(--dart-define=FIREBASE_ENABLED=true)
fi
(cd "$ROOT/app" && flutter build web --release "${web_args[@]}")
(cd "$ROOT/app" && flutter build apk --release "${mobile_args[@]}")
