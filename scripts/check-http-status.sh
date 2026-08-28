#!/usr/bin/env bash
#
# check-http-status.sh
#
# Validates HTTP status codes for a list of URLs, typically the URL set of a
# WordPress site prior to static export, or the deployed static site after
# migration. This script performs a status check only. A 200 response does
# not, by itself, confirm a successful migration -- see check-html-completeness.sh
# and compare-structure.sh for content-level validation.
#
# Usage:
#   ./check-http-status.sh <urls-file>
#
# Input file format: one absolute URL per line. Blank lines and lines
# starting with # are ignored.
#
# Example:
#   ./check-http-status.sh ../examples/urls.txt

set -euo pipefail

URLS_FILE="${1:-}"

if [[ -z "$URLS_FILE" ]]; then
  echo "Usage: $0 <urls-file>" >&2
  exit 1
fi

if [[ ! -f "$URLS_FILE" ]]; then
  echo "Error: URL list file not found: $URLS_FILE" >&2
  exit 1
fi

if ! command -v curl >/dev/null 2>&1; then
  echo "Error: curl is required and was not found on this system." >&2
  exit 1
fi

FAIL_COUNT=0
REDIRECT_COUNT=0
OK_COUNT=0
TOTAL=0

echo "Technical SEO Toolkit: HTTP Status Validation"
echo "Source: $URLS_FILE"
echo "------------------------------------------------------------"

while IFS= read -r URL || [[ -n "$URL" ]]; do
  # Skip blank lines and comments.
  [[ -z "$URL" || "$URL" =~ ^# ]] && continue

  TOTAL=$((TOTAL + 1))

  STATUS=$(curl -o /dev/null -s -L -w "%{http_code}" --max-time 15 "$URL" || echo "000")

  case "$STATUS" in
    200)
      OK_COUNT=$((OK_COUNT + 1))
      echo "[OK]       $STATUS  $URL"
      ;;
    301|302|307|308)
      REDIRECT_COUNT=$((REDIRECT_COUNT + 1))
      echo "[REDIRECT] $STATUS  $URL"
      ;;
    000)
      FAIL_COUNT=$((FAIL_COUNT + 1))
      echo "[ERROR]    Connection failed  $URL"
      ;;
    *)
      FAIL_COUNT=$((FAIL_COUNT + 1))
      echo "[FAIL]     $STATUS  $URL"
      ;;
  esac
done < "$URLS_FILE"

echo "------------------------------------------------------------"
echo "Total checked: $TOTAL | OK: $OK_COUNT | Redirects: $REDIRECT_COUNT | Failed: $FAIL_COUNT"

if [[ $FAIL_COUNT -gt 0 ]]; then
  exit 1
fi

exit 0
