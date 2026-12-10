#!/usr/bin/env bash
set -euo pipefail

ROOT="$(cd "$(dirname "$0")/.." && pwd)"
cd "$ROOT"

: "${GITLAB_SSH_URL:?Задайте полный SSH URL приватного GitLab-пакета}"
: "${GITLAB_PACKAGE_REF:?Задайте тег, ветку или полный SHA коммита}"

python3 - "$GITLAB_SSH_URL" "$GITLAB_PACKAGE_REF" <<'PYCODE'
from pathlib import Path
import json
import sys
url, ref = sys.argv[1:]
manifest = Path("pubspec_overrides.yaml")
manifest.write_text(
    "dependency_overrides:\n"
    "  clock:\n"
    "    git:\n"
    f"      url: {json.dumps(url)}\n"
    f"      ref: {json.dumps(ref)}\n",
    encoding="utf-8",
)
PYCODE

(cd "$ROOT/app" && flutter pub get)
