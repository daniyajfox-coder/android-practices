#!/usr/bin/env bash
set -euo pipefail

ROOT="$(cd "$(dirname "$0")/.." && pwd)"
cd "$ROOT"
if [[ "${1:-}" == "--watch" ]]; then
  (cd "$ROOT/app" && dart run build_runner watch --delete-conflicting-outputs --verbose-durations)
else
  (cd "$ROOT/app" && dart run build_runner build --delete-conflicting-outputs --verbose-durations)
fi
