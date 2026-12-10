#!/usr/bin/env bash
set -euo pipefail

ROOT="$(cd "$(dirname "$0")/.." && pwd)"
(cd "$ROOT/app" && flutter pub deps --style=compact) | grep -E '(^|[[:space:]])(http|dio)([[:space:]]|$)' || true
