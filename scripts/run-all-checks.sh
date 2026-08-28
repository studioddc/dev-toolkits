#!/usr/bin/env bash
#
# run-all-checks.sh
#
# Orchestrates the full validation checklist against a static export before
# it is treated as deployment-ready, and before the source WordPress
# installation is retired.
#
# This script does not replace judgment. It aggregates automated checks;
# passing all of them is a precondition for sign-off, not a substitute for
# reviewing key templates manually. See docs/validation-checklist.md.
#
# Usage:
#   ./run-all-checks.sh <config-file>
#
# Config file: shell-sourceable key=value pairs. See examples/migration.env.example.

set -uo pipefail

CONFIG_FILE="${1:-}"

if [[ -z "$CONFIG_FILE" || ! -f "$CONFIG_FILE" ]]; then
  echo "Usage: $0 <config-file>" >&2
  echo "Example: $0 ../examples/migration.env.example" >&2
  exit 1
fi

# shellcheck source=/dev/null
source "$CONFIG_FILE"

: "${STATIC_DIR:?STATIC_DIR must be set in the config file}"
: "${EXPECTED_DOMAIN:?EXPECTED_DOMAIN must be set in the config file}"

BASE_PATH="${BASE_PATH:-}"
REFERENCE_DIR="${REFERENCE_DIR:-}"
REDIRECTS_FILE="${REDIRECTS_FILE:-}"
URLS_FILE="${URLS_FILE:-}"

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
FAILED_CHECKS=()

run_check() {
  local NAME="$1"
  shift
  echo ""
  echo "============================================================"
  echo "Running: $NAME"
  echo "============================================================"
  if ! "$@"; then
    FAILED_CHECKS+=("$NAME")
  fi
}

run_check "HTML Completeness"       "$SCRIPT_DIR/check-html-completeness.sh" "$STATIC_DIR"
run_check "Broken Internal Links"   "$SCRIPT_DIR/check-broken-links.sh" "$STATIC_DIR"
run_check "Missing Assets"          "$SCRIPT_DIR/check-missing-assets.sh" "$STATIC_DIR"
run_check "Root-Relative URLs"      "$SCRIPT_DIR/check-root-relative-urls.sh" "$STATIC_DIR" "$BASE_PATH"
run_check "Canonical and Redirects" "$SCRIPT_DIR/check-canonical-and-redirects.sh" "$STATIC_DIR" "$EXPECTED_DOMAIN" "$REDIRECTS_FILE"
run_check "Sitemap and Robots.txt"  "$SCRIPT_DIR/check-sitemap-robots.sh" "$STATIC_DIR" "$EXPECTED_DOMAIN"

if [[ -n "$REFERENCE_DIR" ]]; then
  run_check "Structural Comparison" "$SCRIPT_DIR/compare-structure.sh" "$REFERENCE_DIR" "$STATIC_DIR"
fi

if [[ -n "$URLS_FILE" ]]; then
  run_check "HTTP Status" "$SCRIPT_DIR/check-http-status.sh" "$URLS_FILE"
fi

echo ""
echo "============================================================"
echo "Migration Validation Summary"
echo "============================================================"

if [[ ${#FAILED_CHECKS[@]} -eq 0 ]]; then
  echo "All checks passed. This does not replace a manual review of key"
  echo "templates and visual structure before final sign-off."
  exit 0
else
  echo "Failed checks:"
  for CHECK in "${FAILED_CHECKS[@]}"; do
    echo "  - $CHECK"
  done
  echo ""
  echo "Result: NOT READY FOR DEPLOYMENT. Resolve the issues above before"
  echo "proceeding, and do not retire the source WordPress installation."
  exit 1
fi
