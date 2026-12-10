#!/usr/bin/env bash
set -euo pipefail

ROOT="$(cd "$(dirname "$0")/.." && pwd)"
cd "$ROOT"
(cd "$ROOT/app" && flutter pub get)
(cd app && dart run dart_audit audit --lockfile ../pubspec.lock)
(cd app && dart run dart_audit typosquat)
bash scripts/generate_licenses.sh
python3 scripts/check_gpl.py
