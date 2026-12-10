from pathlib import Path
import re
import sys

root = Path(__file__).resolve().parents[1]
version = sys.argv[1] if len(sys.argv) > 1 else "1.0.1"
if not re.fullmatch(r"\d+\.\d+\.\d+(?:\+\d+)?", version):
    raise SystemExit("Версия должна иметь формат MAJOR.MINOR.PATCH[+BUILD]")

manifests = [
    root / "app/pubspec.yaml",
    root / "packages/api_client/pubspec.yaml",
    root / "packages/ui_kit/pubspec.yaml",
    root / "packages/ui_kit/example/pubspec.yaml",
    root / "packages/core_utils/pubspec.yaml",
    root / "packages/my_math/pubspec.yaml",
]

for manifest in manifests:
    text = manifest.read_text(encoding="utf-8")
    updated, count = re.subn(
        r"(?m)^version: .+$", f"version: {version}", text, count=1
    )
    if count != 1:
        raise SystemExit(f"Не найдено поле version: {manifest}")
    manifest.write_text(updated, encoding="utf-8")
