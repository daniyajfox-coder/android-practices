#!/usr/bin/env bash
set -euo pipefail

ROOT="$(cd "$(dirname "$0")/.." && pwd)"
cd "$ROOT"
dart pub cache clean
(cd "$ROOT/app" && flutter pub get)
