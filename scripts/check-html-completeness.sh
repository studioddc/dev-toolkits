#!/usr/bin/env bash
#
# check-html-completeness.sh
#
# A successful HTTP response does not confirm a successful migration. Static
# exporters can produce pages that load with status 200 while missing their
# title, navigation, main content region, or SEO metadata -- often because a
# JavaScript-rendered section failed to export, or a template fragment broke
# silently.
#
# This script checks that each exported page contains the structural elements
# a page in this project is expected to have, based on a simple marker list.
#
# Usage:
#   ./check-html-completeness.sh <static-export-dir> [markers-file]
#
# Markers file: one required string or tag pattern per line, checked against
# every HTML file. If omitted, a sensible default marker set is used
# (title tag, one h1, a nav element, a main or content region, a meta
# description, and a closing body tag as a basic truncation check).

set -euo pipefail

EXPORT_DIR="${1:-}"
MARKERS_FILE="${2:-}"

if [[ -z "$EXPORT_DIR" ]]; then
  echo "Usage: $0 <static-export-dir> [markers-file]" >&2
  exit 1
fi

if [[ ! -d "$EXPORT_DIR" ]]; then
  echo "Error: directory not found: $EXPORT_DIR" >&2
  exit 1
fi

echo "Technical SEO Toolkit: HTML Completeness Check"
echo "Export directory: $EXPORT_DIR"
echo "------------------------------------------------------------"
echo "Note: this check validates structural presence, not visual rendering."
echo "Pair it with a manual or visual review of key page templates before"
echo "considering a migration complete."
echo "------------------------------------------------------------"

INCOMPLETE_COUNT=0
CHECKED_COUNT=0

check_markers_default() {
  local FILE="$1"
  local ISSUES=""

  grep -qi "<title>" "$FILE" || ISSUES="${ISSUES}missing <title>; "
  grep -qE "<h1[ >]" "$FILE" || ISSUES="${ISSUES}missing <h1>; "
  grep -qE "<nav[ >]" "$FILE" || ISSUES="${ISSUES}missing <nav>; "
  grep -qE "<(main|article)[ >]|id=\"content\"|class=\"content\"" "$FILE" || ISSUES="${ISSUES}missing main content region; "
  grep -qE 'name="description"' "$FILE" || ISSUES="${ISSUES}missing meta description; "
  grep -qi "</body>" "$FILE" || ISSUES="${ISSUES}missing closing </body> (possible truncated export); "

  echo "$ISSUES"
}

while IFS= read -r -d '' HTML_FILE; do
  CHECKED_COUNT=$((CHECKED_COUNT + 1))

  if [[ -n "$MARKERS_FILE" ]]; then
    ISSUES=""
    while IFS= read -r MARKER || [[ -n "$MARKER" ]]; do
      [[ -z "$MARKER" || "$MARKER" =~ ^# ]] && continue
      grep -qF "$MARKER" "$HTML_FILE" || ISSUES="${ISSUES}missing '${MARKER}'; "
    done < "$MARKERS_FILE"
  else
    ISSUES=$(check_markers_default "$HTML_FILE")
  fi

  if [[ -n "$ISSUES" ]]; then
    INCOMPLETE_COUNT=$((INCOMPLETE_COUNT + 1))
    echo "[INCOMPLETE] $HTML_FILE -> $ISSUES"
  fi
done < <(find "$EXPORT_DIR" -type f -name "*.html" -print0)

echo "------------------------------------------------------------"
echo "Pages checked: $CHECKED_COUNT | Incomplete: $INCOMPLETE_COUNT"

if [[ $INCOMPLETE_COUNT -gt 0 ]]; then
  exit 1
fi

exit 0
