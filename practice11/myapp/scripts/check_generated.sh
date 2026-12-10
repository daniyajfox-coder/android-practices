#!/usr/bin/env bash
set -euo pipefail

ROOT="$(cd "$(dirname "$0")/.." && pwd)"
cd "$ROOT"
(cd "$ROOT/app" && dart run build_runner build --delete-conflicting-outputs)
for generated in \
  app/lib/models/user.g.dart \
  app/lib/models/profile.freezed.dart \
  app/lib/routing/app_router.gr.dart \
  app/lib/services/post_api.g.dart \
  app/lib/di/injection.config.dart \
  app/lib/data/app_database.g.dart \
  app/lib/gen/assets.gen.dart; do
  test -f "$generated"
done
