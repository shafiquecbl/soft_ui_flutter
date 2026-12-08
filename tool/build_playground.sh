#!/usr/bin/env bash
set -euo pipefail
cd "$(dirname "$0")/../example"
base="${1:-/soft_ui_flutter/}"
if [[ "$base" != /* || "$base" != */ ]]; then
  echo "Pass a base path starting and ending with /." >&2
  exit 2
fi
flutter build web --release --no-web-resources-cdn --base-href "${base}preview/" --target lib/playground.dart
out=build/playground
mkdir -p "$out/preview"
rsync -a --delete --delete-excluded --exclude="*.symbols" --exclude="*.map" build/web/ "$out/preview/"
cp playground_site/{index.html,playground.css,playground.js} "$out/"
touch "$out/.nojekyll"
