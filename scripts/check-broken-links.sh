#!/usr/bin/env bash
#
# check-broken-links.sh
#
# Scans a static export directory for internal href references and verifies
# that each one resolves to an existing file within the export. This catches
# broken internal links introduced during static export or URL rewriting,
# before deployment.
#
# Usage:
#   ./check-broken-links.sh <static-export-dir>
#
# Notes:
#   - Only internal links are checked (relative paths, or root-relative paths
#     starting with a single slash). External links (http:// or https://
#     pointing to a different host) are skipped.
#   - Directory-style links (ending in /) are resolved against index.html.
#   - This script does not modify any files.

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

echo "Technical SEO Toolkit: Broken Internal Link Check"
echo "Export directory: $EXPORT_DIR"
echo "------------------------------------------------------------"

BROKEN_COUNT=0
CHECKED_COUNT=0

while IFS= read -r -d '' HTML_FILE; do
  FILE_DIR=$(dirname "$HTML_FILE")

  # Extract href="..." values, ignoring external links, mailto, tel, and anchors only.
  while IFS= read -r LINK; do
    [[ -z "$LINK" ]] && continue

    # Skip external, mailto, tel, and pure-fragment links.
    if [[ "$LINK" =~ ^https?:// || "$LINK" =~ ^mailto: || "$LINK" =~ ^tel: || "$LINK" =~ ^# ]]; then
      continue
    fi

    # Strip query string and fragment before resolving to a file.
    CLEAN_LINK="${LINK%%\?*}"
    CLEAN_LINK="${CLEAN_LINK%%#*}"
    [[ -z "$CLEAN_LINK" ]] && continue

    CHECKED_COUNT=$((CHECKED_COUNT + 1))

    if [[ "$CLEAN_LINK" == /* ]]; then
      TARGET="$EXPORT_DIR$CLEAN_LINK"
    else
      TARGET="$FILE_DIR/$CLEAN_LINK"
    fi

    if [[ "$TARGET" == */ ]]; then
      TARGET="${TARGET}index.html"
    fi

    if [[ ! -e "$TARGET" && ! -e "$TARGET/index.html" ]]; then
      BROKEN_COUNT=$((BROKEN_COUNT + 1))
      echo "[BROKEN] $HTML_FILE -> $LINK"
    fi
  done < <(grep -oE 'href="[^"]*"' "$HTML_FILE" | sed -E 's/href="([^"]*)"/\1/')

done < <(find "$EXPORT_DIR" -type f -name "*.html" -print0)

echo "------------------------------------------------------------"
echo "Internal links checked: $CHECKED_COUNT | Broken: $BROKEN_COUNT"

if [[ $BROKEN_COUNT -gt 0 ]]; then
  exit 1
fi

exit 0
