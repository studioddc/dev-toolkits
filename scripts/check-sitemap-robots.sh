#!/usr/bin/env bash
#
# check-sitemap-robots.sh
#
# Validates the presence and basic structural correctness of sitemap.xml and
# robots.txt in a static export, and checks that both reference the expected
# live domain rather than a staging or export-time domain.
#
# Usage:
#   ./check-sitemap-robots.sh <static-export-dir> <expected-domain>

set -euo pipefail

EXPORT_DIR="${1:-}"
EXPECTED_DOMAIN="${2:-}"

if [[ -z "$EXPORT_DIR" || -z "$EXPECTED_DOMAIN" ]]; then
  echo "Usage: $0 <static-export-dir> <expected-domain>" >&2
  exit 1
fi

if [[ ! -d "$EXPORT_DIR" ]]; then
  echo "Error: directory not found: $EXPORT_DIR" >&2
  exit 1
fi

echo "Technical SEO Toolkit: Sitemap and Robots.txt Check"
echo "Export directory: $EXPORT_DIR"
echo "Expected domain: $EXPECTED_DOMAIN"
echo "------------------------------------------------------------"

ISSUES=0

SITEMAP="$EXPORT_DIR/sitemap.xml"
if [[ ! -f "$SITEMAP" ]]; then
  echo "[MISSING] sitemap.xml not found at export root."
  ISSUES=$((ISSUES + 1))
else
  if ! grep -q "<urlset" "$SITEMAP"; then
    echo "[INVALID] sitemap.xml does not contain a <urlset> element."
    ISSUES=$((ISSUES + 1))
  fi

  # Match the domain as an actual host (optionally under https://, optionally
  # with a www. prefix), not as a loose substring -- "staging.example.com"
  # must not be mistaken for a match against "example.com".
  DOMAIN_PATTERN="https?://(www\\.)?${EXPECTED_DOMAIN//./\\.}(/|$)"

  LOC_COUNT=$(grep -o "<loc>" "$SITEMAP" | wc -l | tr -d ' ')
  WRONG_DOMAIN_LOCS=$(grep -oE '<loc>[^<]*</loc>' "$SITEMAP" | grep -vcE "$DOMAIN_PATTERN" || true)

  echo "sitemap.xml: $LOC_COUNT URL entries found."
  if [[ "$WRONG_DOMAIN_LOCS" -gt 0 ]]; then
    echo "[DOMAIN MISMATCH] $WRONG_DOMAIN_LOCS sitemap entries do not reference $EXPECTED_DOMAIN."
    ISSUES=$((ISSUES + 1))
  fi
fi

ROBOTS="$EXPORT_DIR/robots.txt"
if [[ ! -f "$ROBOTS" ]]; then
  echo "[MISSING] robots.txt not found at export root."
  ISSUES=$((ISSUES + 1))
else
  if grep -qE "^Disallow:\s*/\s*$" "$ROBOTS"; then
    echo "[BLOCKING] robots.txt disallows the entire site (Disallow: /)."
    echo "This is expected on staging environments but must not ship to production."
    ISSUES=$((ISSUES + 1))
  fi

  if ! grep -qi "^Sitemap:" "$ROBOTS"; then
    echo "[NOTICE] robots.txt does not declare a Sitemap directive."
  else
    ROBOTS_SITEMAP_LINE=$(grep -i "^Sitemap:" "$ROBOTS" || true)
    if [[ -n "$ROBOTS_SITEMAP_LINE" ]] && ! echo "$ROBOTS_SITEMAP_LINE" | grep -qE "$DOMAIN_PATTERN"; then
      echo "[DOMAIN MISMATCH] $ROBOTS_SITEMAP_LINE does not reference $EXPECTED_DOMAIN."
      ISSUES=$((ISSUES + 1))
    fi
  fi
fi

echo "------------------------------------------------------------"
echo "Issues found: $ISSUES"

if [[ $ISSUES -gt 0 ]]; then
  exit 1
fi

exit 0
