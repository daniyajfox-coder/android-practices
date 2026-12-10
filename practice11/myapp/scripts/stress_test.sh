#!/usr/bin/env bash
set -euo pipefail

ROOT="$(cd "$(dirname "$0")/.." && pwd)"
cd "$ROOT"
(cd "$ROOT/app" && flutter pub get)
(cd "$ROOT/app" && dart run build_runner build --delete-conflicting-outputs --verbose-durations)
(cd app && flutter analyze --fatal-infos --fatal-warnings)
(cd app && flutter test)
args=()
if [[ "${FIREBASE_ENABLED:-false}" == "true" ]]; then
  args+=(--dart-define=FIREBASE_ENABLED=true)
fi
if [[ -n "${GOOGLE_MAPS_API_KEY:-}" ]]; then
  bash "$ROOT/scripts/configure_maps_key.sh"
  args+=(--dart-define=GOOGLE_MAPS_ENABLED=true)
fi
(cd app && flutter build apk --release "${args[@]}")
