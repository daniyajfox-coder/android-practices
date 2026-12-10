#!/usr/bin/env bash
set -euo pipefail

ROOT="$(cd "$(dirname "$0")/.." && pwd)"
bash "$ROOT/scripts/prepare.sh"
args=()
if [[ -n "${GOOGLE_MAPS_API_KEY:-}" ]]; then
  bash "$ROOT/scripts/configure_maps_key.sh"
  args+=(--dart-define=GOOGLE_MAPS_ENABLED=true)
fi
(cd "$ROOT/app" && flutter build web --release "${args[@]}")
