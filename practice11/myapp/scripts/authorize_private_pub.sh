#!/usr/bin/env bash
set -euo pipefail

: "${PUB_HOSTED_URL:?Задайте PUB_HOSTED_URL}"
: "${PUB_TOKEN:?Задайте PUB_TOKEN в окружении CI}"
dart pub token add "$PUB_HOSTED_URL" --env-var PUB_TOKEN
