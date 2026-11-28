#!/usr/bin/env bash
# Download the latest PlatformIO Markdown docs into a cache folder.
# Print the docs folder path on the last line. Reuse the cache if it exists.
# Usage: fetch_docs.sh [--refresh]
set -euo pipefail

REPO="ianscrivener/platformio-docs-markdown"
ASSET="platformio-docs-markdown.zip"
CACHE="${PIO_DOCS_CACHE:-$HOME/.cache/platformio-docs-markdown}"
DOCS="$CACHE/platformio-docs-markdown"

if [[ "${1:-}" == "--refresh" ]]; then rm -rf "$CACHE"; fi

if [[ -f "$DOCS/index.md" ]]; then
  echo "$DOCS"
  exit 0
fi

mkdir -p "$CACHE"
TMP="$(mktemp -d)"
trap 'rm -rf "$TMP"' EXIT

curl -fsSL -o "$TMP/$ASSET" \
  "https://github.com/$REPO/releases/latest/download/$ASSET"
unzip -q "$TMP/$ASSET" -d "$CACHE"

# The zip can hold the files at top level or in one folder. Handle both.
if [[ ! -f "$DOCS/index.md" ]]; then
  if [[ -f "$CACHE/index.md" ]]; then
    mkdir -p "$DOCS"
    find "$CACHE" -mindepth 1 -maxdepth 1 ! -name "platformio-docs-markdown" -exec mv {} "$DOCS"/ \;
  fi
fi

[[ -f "$DOCS/index.md" ]] || { echo "ERROR: docs not found after unzip" >&2; exit 1; }
echo "$DOCS"
