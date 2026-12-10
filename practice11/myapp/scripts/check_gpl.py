from pathlib import Path
import json
import re
import sys

root = Path(__file__).resolve().parents[1]
license_file = root / "app/assets/licenses/oss_licenses.json"
if not license_file.is_file():
    raise SystemExit("Сначала запустите scripts/generate_licenses.sh")

payload = json.loads(license_file.read_text(encoding="utf-8"))
content = json.dumps(payload, ensure_ascii=False)
blocked = re.compile(
    r"\b(?:AGPL|GPL)(?:[- ]?\d(?:\.\d)*)?\b",
    re.IGNORECASE,
)
if blocked.search(content):
    print("Обнаружена зависимость с GPL/AGPL-лицензией", file=sys.stderr)
    raise SystemExit(1)
print("Обозначения лицензий GPL/AGPL не найдены")
