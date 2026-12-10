#!/usr/bin/env bash
set -euo pipefail

ROOT="$(cd "$(dirname "$0")/.." && pwd)"
bash "$ROOT/scripts/prepare.sh"
cd "$ROOT/app/ios"
rm -rf Pods Podfile.lock .symlinks
pod cache clean --all
pod repo update
if [[ "$(uname -m)" == "arm64" ]] && command -v arch >/dev/null 2>&1; then
  arch -x86_64 pod install
else
  pod install
fi
cd "$ROOT"
(cd app && flutter run)
