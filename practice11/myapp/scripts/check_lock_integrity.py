from pathlib import Path
import re
import sys

lock = Path(__file__).resolve().parents[1] / "pubspec.lock"
if not lock.is_file():
    raise SystemExit("Сначала выполните flutter pub get")

content = lock.read_text(encoding="utf-8")
match = re.search(
    r"(?ms)^  flutter_lints:\n(?P<entry>(?:^    .*\n|^\n)*)",
    content,
)
if match is None:
    raise SystemExit("Пакет flutter_lints отсутствует в pubspec.lock")
entry = match.group("entry")
# Контрольная сумма архива не даёт подменить код пакета на сервере (атака на цепочку поставок).
if re.search(r"(?m)^      (?:sha256|integrity):\s*\S+", entry) is None:
    raise SystemExit("У flutter_lints отсутствует контрольная сумма")

print("Контрольная сумма flutter_lints присутствует в pubspec.lock")
