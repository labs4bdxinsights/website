#!/usr/bin/env bash
set -euo pipefail
cd "$(git rev-parse --show-toplevel)"

stage=$(mktemp -d)
trap 'rm -rf "$stage"' EXIT
theme="$stage/bdx-insights"
mkdir -p "$theme/dist"
cp wordpress/bdx-insights/*.php wordpress/bdx-insights/style.css "$theme/"
cp -R dist/assets dist/*.html "$theme/dist/"
for file in "$theme"/*.php; do php -l "$file"; done
for page in index claude partner-brief; do test -s "$theme/dist/$page.html"; done
node --check "$theme/dist/assets/site.js"
find "$theme" -type d -exec chmod 755 {} +
find "$theme" -type f -exec chmod 644 {} +
mkdir -p build
tar -czf build/bdx-insights.tar.gz -C "$stage" bdx-insights
(cd "$stage" && zip -qr bdx-insights.zip bdx-insights)
mv "$stage/bdx-insights.zip" build/
