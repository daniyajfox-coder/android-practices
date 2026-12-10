#!/usr/bin/env bash
set -euo pipefail

ROOT="$(cd "$(dirname "$0")/.." && pwd)"
cd "$ROOT"

: "${HTTP_FORK_PATH:?Задайте путь к локальной копии пакета http}"
[[ -f "$HTTP_FORK_PATH/pubspec.yaml" ]] || {
  echo "В указанной папке нет pubspec.yaml" >&2
  exit 2
}

python3 - "$HTTP_FORK_PATH" <<'PYCODE'
from pathlib import Path
import json
import sys
path = Path(sys.argv[1]).resolve()
Path("pubspec_overrides.yaml").write_text(
    "dependency_overrides:\n  http:\n    path: " + json.dumps(str(path)) + "\n",
    encoding="utf-8",
)
PYCODE
(cd "$ROOT/app" && flutter pub get)
