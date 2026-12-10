#!/usr/bin/env bash
set -euo pipefail

ROOT="$(cd "$(dirname "$0")/.." && pwd)"
cd "$ROOT"
# Current — установленная версия, Upgradable — доступное обновление, Resolvable — совместимая версия, Latest — последний выпуск.
(cd "$ROOT/app" && flutter pub get)
(cd "$ROOT/app" && flutter pub deps --style=compact)
(cd "$ROOT/app" && flutter pub outdated)
