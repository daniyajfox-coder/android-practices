#!/usr/bin/env sh
set -eu

ROOT_DIR=$(CDPATH= cd -- "$(dirname -- "$0")/.." && pwd)
cd "$ROOT_DIR"

flutter pub get
dart run build_runner build --delete-conflicting-outputs
dart format lib test packages/shared_ui/lib
flutter analyze
flutter test
