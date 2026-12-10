#!/usr/bin/env bash
set -euo pipefail

ROOT="$(cd "$(dirname "$0")/.." && pwd)"
: "${GOOGLE_MAPS_API_KEY:?Задайте GOOGLE_MAPS_API_KEY в окружении}"
if [[ ! "$GOOGLE_MAPS_API_KEY" =~ ^[A-Za-z0-9_-]+$ ]]; then
  echo "GOOGLE_MAPS_API_KEY содержит недопустимые символы" >&2
  exit 2
fi

python3 - "$ROOT/app/ios/Flutter/Secrets.xcconfig" <<'PYCODE'
from pathlib import Path
import os
import re
import sys

path = Path(sys.argv[1])
content = path.read_text(encoding="utf-8") if path.exists() else ""
content = re.sub(r"(?m)^GOOGLE_MAPS_API_KEY\s*=.*$\n?", "", content)
content = re.sub(r"(?m)^PRODUCT_BUNDLE_IDENTIFIER\s*=.*$", "", content)
content = content.rstrip() + "\n"
content += f"GOOGLE_MAPS_API_KEY = {os.environ['GOOGLE_MAPS_API_KEY']}\n"
content += "PRODUCT_BUNDLE_IDENTIFIER = ru.university.myapp\n"
path.write_text(content, encoding="utf-8")
PYCODE

cat > "$ROOT/app/web/maps_key.js" <<JSCODE
window.GOOGLE_MAPS_API_KEY = "$GOOGLE_MAPS_API_KEY";
JSCODE
