#!/usr/bin/env bash
set -euo pipefail

cd "$(dirname "$0")/.."

for package in api_client my_math; do
  (cd "packages/$package" && dart pub publish --dry-run)
done
