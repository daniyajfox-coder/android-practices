#!/usr/bin/env bash
set -euo pipefail

ROOT="$(cd "$(dirname "$0")/.." && pwd)"
(cd "$ROOT/app" && flutter pub deps --style=compact)
python3 "$ROOT/scripts/dependency_graph_depth.py"
