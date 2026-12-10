#!/usr/bin/env bash
set -euo pipefail

ROOT="$(cd "$(dirname "$0")/.." && pwd)"
cd "$ROOT"

: "${GIT_REPOSITORY:?Задайте URL Git-репозитория}"
: "${GIT_COMMIT_SHA:?Задайте полный SHA коммита}"
[[ "$GIT_COMMIT_SHA" =~ ^[0-9a-fA-F]{40}$ ]] || {
  echo "GIT_COMMIT_SHA должен содержать 40 шестнадцатеричных символов" >&2
  exit 2
}

python3 - "$GIT_REPOSITORY" "$GIT_COMMIT_SHA" <<'PYCODE'
from pathlib import Path
import json
import sys
url, sha = sys.argv[1:]
Path("pubspec_overrides.yaml").write_text(
    "dependency_overrides:\n"
    "  clock:\n"
    "    git:\n"
    f"      url: {json.dumps(url)}\n"
    f"      ref: {sha}\n",
    encoding="utf-8",
)
PYCODE
(cd "$ROOT/app" && flutter pub get)
