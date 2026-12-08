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
stage=$(mktemp -d build/playground-stage.XXXXXX)
trap 'rm -rf "$stage"' EXIT
mkdir -p "$stage/preview" "$out/releases"
rsync -a --exclude='*.symbols' --exclude='*.map' --exclude='.last_build_id' build/web/ "$stage/preview/"
# Resolve the iframe's Flutter bootstrap, fonts and renderer from its own release.
sed 's|<base href="[^"]*">|<base href="./">|' build/web/index.html > "$stage/preview/index.html"
grep -q '<base href="./">' "$stage/preview/index.html"
cp playground_site/{index.html,playground.css,playground.js} "$stage/"

release=$(cd "$stage" && find . -type f | LC_ALL=C sort | while IFS= read -r file; do
  shasum -a 256 "$file"
done | shasum -a 256 | cut -c1-16)
sed -e "s|href=\"playground.css\"|href=\"releases/$release/playground.css\"|" \
    -e "s|src=\"playground.js\"|src=\"releases/$release/playground.js\"|" \
    "$stage/index.html" > "$stage/entry.html"
rm "$stage/index.html"
mv "$stage/entry.html" "$out/index.next"
if [[ ! -d "$out/releases/$release" ]]; then
  mv "$stage" "$out/releases/$release"
fi
mv "$out/index.next" "$out/index.html"
touch "$out/.nojekyll"
