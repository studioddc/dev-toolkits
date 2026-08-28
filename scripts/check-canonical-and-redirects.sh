#!/usr/bin/env bash
#
# check-canonical-and-redirects.sh
#
# Validates two distinct things that are frequently confused during a
# migration:
#
#   1. Canonical tags in the static export -- every HTML file should carry a
#      single <link rel="canonical"> pointing to the intended live domain,
#      not a staging or export-time domain.
#
#   2. A redirects mapping file -- checked for structural validity (no
#      duplicate sources, no source mapped to itself, destination present).
#      This does not test the redirects live; use check-http-status.sh
#      against the deployed URLs for that.
#
# Usage:
#   ./check-canonical-and-redirects.sh <static-export-dir> <expected-domain> [redirects-file]
#
# Redirects file format (CSV, no header): source_path,destination_path,type
# Example line: /old-page/,/new-page/,301

set -euo pipefail

EXPORT_DIR="${1:-}"
EXPECTED_DOMAIN="${2:-}"
REDIRECTS_FILE="${3:-}"

if [[ -z "$EXPORT_DIR" || -z "$EXPECTED_DOMAIN" ]]; then
  echo "Usage: $0 <static-export-dir> <expected-domain> [redirects-file]" >&2
  echo "Example: $0 ../examples/static-site example.com ../examples/redirects.csv" >&2
  exit 1
fi

if [[ ! -d "$EXPORT_DIR" ]]; then
  echo "Error: directory not found: $EXPORT_DIR" >&2
  exit 1
fi

echo "Technical SEO Toolkit: Canonical URL and Redirect Mapping Check"
echo "Export directory: $EXPORT_DIR"
echo "Expected domain: $EXPECTED_DOMAIN"
echo "------------------------------------------------------------"

MISSING_CANONICAL=0
WRONG_DOMAIN_CANONICAL=0
CHECKED_PAGES=0

while IFS= read -r -d '' HTML_FILE; do
  CHECKED_PAGES=$((CHECKED_PAGES + 1))
  CANONICAL=$(grep -oE '<link[^>]*rel="canonical"[^>]*>' "$HTML_FILE" | grep -oE 'href="[^"]*"' | sed -E 's/href="([^"]*)"/\1/' || true)

  if [[ -z "$CANONICAL" ]]; then
    MISSING_CANONICAL=$((MISSING_CANONICAL + 1))
    echo "[MISSING CANONICAL] $HTML_FILE"
  else
    # Extract the host only, so "staging.example.com" is not mistaken for a
    # match against "example.com" via a loose substring comparison.
    CANONICAL_HOST=$(echo "$CANONICAL" | sed -E 's#^[a-zA-Z]+://##; s#/.*$##')
    if [[ "$CANONICAL_HOST" != "$EXPECTED_DOMAIN" && "$CANONICAL_HOST" != "www.$EXPECTED_DOMAIN" ]]; then
      WRONG_DOMAIN_CANONICAL=$((WRONG_DOMAIN_CANONICAL + 1))
      echo "[WRONG DOMAIN] $HTML_FILE -> $CANONICAL"
    fi
  fi
done < <(find "$EXPORT_DIR" -type f -name "*.html" -print0)

echo "------------------------------------------------------------"
echo "Pages checked: $CHECKED_PAGES | Missing canonical: $MISSING_CANONICAL | Wrong domain: $WRONG_DOMAIN_CANONICAL"

REDIRECT_ISSUES=0

if [[ -n "$REDIRECTS_FILE" ]]; then
  if [[ ! -f "$REDIRECTS_FILE" ]]; then
    echo "Error: redirects file not found: $REDIRECTS_FILE" >&2
    exit 1
  fi

  echo ""
  echo "Validating redirects file: $REDIRECTS_FILE"
  echo "------------------------------------------------------------"

  declare -A SEEN_SOURCES

  while IFS=',' read -r SOURCE DEST TYPE || [[ -n "$SOURCE" ]]; do
    [[ -z "$SOURCE" || "$SOURCE" =~ ^# ]] && continue

    if [[ -n "${SEEN_SOURCES[$SOURCE]:-}" ]]; then
      REDIRECT_ISSUES=$((REDIRECT_ISSUES + 1))
      echo "[DUPLICATE SOURCE] $SOURCE"
    fi
    SEEN_SOURCES[$SOURCE]=1

    if [[ "$SOURCE" == "$DEST" ]]; then
      REDIRECT_ISSUES=$((REDIRECT_ISSUES + 1))
      echo "[SELF REDIRECT] $SOURCE -> $DEST"
    fi

    if [[ -z "$DEST" ]]; then
      REDIRECT_ISSUES=$((REDIRECT_ISSUES + 1))
      echo "[MISSING DESTINATION] $SOURCE"
    fi

    if [[ -z "$TYPE" ]]; then
      REDIRECT_ISSUES=$((REDIRECT_ISSUES + 1))
      echo "[MISSING TYPE] $SOURCE -> $DEST (expected 301 or 302)"
    fi
  done < "$REDIRECTS_FILE"

  echo "------------------------------------------------------------"
  echo "Redirect mapping issues: $REDIRECT_ISSUES"
fi

TOTAL_ISSUES=$((MISSING_CANONICAL + WRONG_DOMAIN_CANONICAL + REDIRECT_ISSUES))

if [[ $TOTAL_ISSUES -gt 0 ]]; then
  exit 1
fi

exit 0
