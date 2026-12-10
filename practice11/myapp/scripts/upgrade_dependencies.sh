#!/usr/bin/env bash
set -euo pipefail

ROOT="$(cd "$(dirname "$0")/.." && pwd)"
cd "$ROOT"
(cd "$ROOT/app" && flutter pub get)
(cd "$ROOT/app" && flutter pub outdated)
(cd "$ROOT/app" && flutter pub upgrade)
