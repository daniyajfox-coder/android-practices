#!/usr/bin/env bash
set -euo pipefail

ROOT="$(cd "$(dirname "$0")/.." && pwd)"
cd "$ROOT"

: "${JFROG_PUB_URL:?Задайте URL Pub-репозитория JFrog Artifactory}"
: "${JFROG_PUB_TOKEN:?Задайте токен JFrog}"
JFROG_PACKAGE_VERSION="${JFROG_PACKAGE_VERSION:-^1.1.2}"

dart pub token add "$JFROG_PUB_URL" --env-var JFROG_PUB_TOKEN
python3 - "$JFROG_PUB_URL" "$JFROG_PACKAGE_VERSION" <<'PYCODE'
from pathlib import Path
import json
import sys
url, version = sys.argv[1:]
Path("pubspec_overrides.yaml").write_text(
    "dependency_overrides:\n"
    "  clock:\n"
    "    hosted:\n"
    "      name: clock\n"
    f"      url: {json.dumps(url)}\n"
    f"    version: {json.dumps(version)}\n",
    encoding="utf-8",
)
PYCODE
(cd "$ROOT/app" && flutter pub get)
