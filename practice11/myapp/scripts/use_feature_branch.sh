#!/usr/bin/env bash
set -euo pipefail

ROOT="$(cd "$(dirname "$0")/.." && pwd)"
cd "$ROOT"

: "${GITHUB_REPOSITORY_URL:?Задайте URL GitHub-репозитория с пакетом clock}"

python3 - "$GITHUB_REPOSITORY_URL" <<'PYCODE'
from pathlib import Path
import json
import sys

url = sys.argv[1]
Path('pubspec_overrides.yaml').write_text(
    'dependency_overrides:\n'
    '  clock:\n'
    '    git:\n'
    f'      url: {json.dumps(url)}\n'
    '      ref: feature/dark-theme\n',
    encoding='utf-8',
)
PYCODE
(cd "$ROOT/app" && flutter pub get)
