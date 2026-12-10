#!/usr/bin/env bash
set -euo pipefail

ROOT="$(cd "$(dirname "$0")/.." && pwd)"
cd "$ROOT"
: "${FIREBASE_ENABLED:=false}"
if [[ "$FIREBASE_ENABLED" != "true" ]]; then
  exit 0
fi
[[ -f app/android/app/google-services.json ]] || {
  echo "Не найден app/android/app/google-services.json" >&2
  exit 1
}
[[ -f app/ios/Runner/GoogleService-Info.plist ]] || {
  echo "Не найден app/ios/Runner/GoogleService-Info.plist" >&2
  exit 1
}
python3 -m json.tool app/android/app/google-services.json >/dev/null
plutil -lint app/ios/Runner/GoogleService-Info.plist
