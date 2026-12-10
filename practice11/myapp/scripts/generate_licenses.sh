#!/usr/bin/env bash
set -euo pipefail

ROOT="$(cd "$(dirname "$0")/.." && pwd)"
cd "$ROOT"
(cd "$ROOT/app" && flutter pub get)
(cd app && dart run pubspec_licenses:generate --project-root . --pubspec-lock ../pubspec.lock --json -o assets/licenses/oss_licenses.json)
