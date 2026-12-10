#!/usr/bin/env bash
set -euo pipefail

ROOT="$(cd "$(dirname "$0")/.." && pwd)"
find "$ROOT/app/lib" -type f \( \
  -name '*.g.dart' -o \
  -name '*.freezed.dart' -o \
  -name '*.gr.dart' -o \
  -name '*.config.dart' -o \
  -name 'assets.gen.dart' \
\) -delete
(cd "$ROOT/app" && dart run build_runner clean)
(cd "$ROOT/app" && dart run build_runner build --delete-conflicting-outputs)
