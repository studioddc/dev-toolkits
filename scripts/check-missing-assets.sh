#!/usr/bin/env bash
#
# check-missing-assets.sh
#
# Scans a static export directory for referenced assets (images, stylesheets,
# and scripts) and verifies each referenced file exists in the export. Missing
# assets are one of the most common causes of a static migration that "looks
# broken" despite every page returning HTTP 200.
#
# Usage:
#   ./check-missing-assets.sh <static-export-dir>

set -euo pipefail

EXPORT_DIR="${1:-}"

if [[ -z "$EXPORT_DIR" ]]; then
  echo "Usage: $0 <static-export-dir>" >&2
  exit 1
fi

if [[ ! -d "$EXPORT_DIR" ]]; then
  echo "Error: directory not found: $EXPORT_DIR" >&2
  exit 1
fi

echo "Technical SEO Toolkit: Missing Asset Check"
echo "Export directory: $EXPORT_DIR"
echo "------------------------------------------------------------"

MISSING_COUNT=0
CHECKED_COUNT=0

while IFS= read -r -d '' HTML_FILE; do
  FILE_DIR=$(dirname "$HTML_FILE")

  # Extract src="..." and stylesheet href="...css" references.
  ASSET_REFS=$(
    {
      grep -oE 'src="[^"]*"' "$HTML_FILE" | sed -E 's/src="([^"]*)"/\1/'
      grep -oE 'href="[^"]*\.css[^"]*"' "$HTML_FILE" | sed -E 's/href="([^"]*)"/\1/'
    } || true
  )

  while IFS= read -r ASSET; do
    [[ -z "$ASSET" ]] && continue

    if [[ "$ASSET" =~ ^https?:// || "$ASSET" =~ ^data: ]]; then
      continue
    fi

    CLEAN_ASSET="${ASSET%%\?*}"
    CLEAN_ASSET="${CLEAN_ASSET%%#*}"
    [[ -z "$CLEAN_ASSET" ]] && continue

    CHECKED_COUNT=$((CHECKED_COUNT + 1))

    if [[ "$CLEAN_ASSET" == /* ]]; then
      TARGET="$EXPORT_DIR$CLEAN_ASSET"
    else
      TARGET="$FILE_DIR/$CLEAN_ASSET"
    fi

    if [[ ! -f "$TARGET" ]]; then
      MISSING_COUNT=$((MISSING_COUNT + 1))
      echo "[MISSING] $HTML_FILE -> $ASSET"
    fi
  done <<< "$ASSET_REFS"

done < <(find "$EXPORT_DIR" -type f -name "*.html" -print0)

echo "------------------------------------------------------------"
echo "Asset references checked: $CHECKED_COUNT | Missing: $MISSING_COUNT"

if [[ $MISSING_COUNT -gt 0 ]]; then
  exit 1
fi

exit 0
