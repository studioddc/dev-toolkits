#!/usr/bin/env bash
#
# check-root-relative-urls.sh
#
# Detects root-relative URLs (href="/...", src="/...") in a static export and
# validates them against the intended deployment base path.
#
# THIS CHECK EXISTS BECAUSE OF A SPECIFIC, COMMON MIGRATION FAILURE:
#
# WordPress commonly generates root-relative internal links and asset paths
# (paths beginning with a single "/"). This is correct when the site is
# deployed at the domain root (https://example.com/). It becomes incorrect
# the moment the static export is deployed inside a subdirectory
# (https://static.example.com/project/), because a root-relative path
# resolves against the domain root, not the deployment folder. The result is
# links and assets that silently point outside the intended static project
# directory -- often to a completely different location on the same domain,
# or to nothing at all.
#
# A migration must never ship with root-relative paths that have not been
# explicitly verified against the real deployment base path.
#
# Usage:
#   ./check-root-relative-urls.sh <static-export-dir> [base-path]
#
# Arguments:
#   static-export-dir  Directory containing the exported HTML files.
#   base-path          Optional. The subdirectory the site will be deployed
#                       under, e.g. "/project". If omitted, the script
#                       assumes root deployment ("/") and only reports
#                       root-relative references for awareness.

set -euo pipefail

EXPORT_DIR="${1:-}"
BASE_PATH="${2:-}"

if [[ -z "$EXPORT_DIR" ]]; then
  echo "Usage: $0 <static-export-dir> [base-path]" >&2
  exit 1
fi

if [[ ! -d "$EXPORT_DIR" ]]; then
  echo "Error: directory not found: $EXPORT_DIR" >&2
  exit 1
fi

echo "Technical SEO Toolkit: Root-Relative URL / Subdirectory Deployment Check"
echo "Export directory: $EXPORT_DIR"

if [[ -n "$BASE_PATH" ]]; then
  echo "Expected deployment base path: $BASE_PATH"
else
  echo "No base path supplied. Assuming root deployment (/)."
  echo "If this site will be deployed inside a subdirectory, re-run with that base path."
fi

echo "------------------------------------------------------------"

FLAGGED_COUNT=0
FOUND_COUNT=0

while IFS= read -r -d '' HTML_FILE; do
  while IFS= read -r REF; do
    [[ -z "$REF" ]] && continue

    # Only interested in root-relative references: a single leading slash,
    # not "//" (protocol-relative external URL).
    if [[ "$REF" == /* && "$REF" != //* ]]; then
      FOUND_COUNT=$((FOUND_COUNT + 1))

      if [[ -n "$BASE_PATH" && "$REF" != "$BASE_PATH"* ]]; then
        FLAGGED_COUNT=$((FLAGGED_COUNT + 1))
        echo "[NEEDS REWRITE] $HTML_FILE -> $REF (missing base path $BASE_PATH)"
      elif [[ -z "$BASE_PATH" ]]; then
        echo "[ROOT-RELATIVE] $HTML_FILE -> $REF"
      fi
    fi
  done < <(
    {
      grep -oE 'href="[^"]*"' "$HTML_FILE" | sed -E 's/href="([^"]*)"/\1/'
      grep -oE 'src="[^"]*"' "$HTML_FILE" | sed -E 's/src="([^"]*)"/\1/'
    } || true
  )
done < <(find "$EXPORT_DIR" -type f -name "*.html" -print0)

echo "------------------------------------------------------------"
echo "Root-relative references found: $FOUND_COUNT"

if [[ -n "$BASE_PATH" ]]; then
  echo "References missing the base path prefix: $FLAGGED_COUNT"
  if [[ $FLAGGED_COUNT -gt 0 ]]; then
    echo ""
    echo "Result: FAIL. These references will resolve outside $BASE_PATH when deployed"
    echo "and must be rewritten before this export is considered deployment-ready."
    exit 1
  fi
fi

exit 0
