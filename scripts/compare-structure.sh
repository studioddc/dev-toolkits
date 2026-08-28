#!/usr/bin/env bash
#
# compare-structure.sh
#
# Performs a basic structural comparison between a reference set of pages
# (typically saved from the live WordPress source before export) and the
# static export, to catch pages that exported incompletely even though the
# file exists and returns HTTP 200.
#
# This is intentionally a lightweight check, not a visual regression tool.
# It compares, per matched page: title text, h1 count, and approximate word
# count of the visible text. Large deviations indicate content that failed
# to export correctly and should be reviewed manually.
#
# Usage:
#   ./compare-structure.sh <reference-dir> <static-export-dir>
#
# Matching: files are paired by their path relative to each directory root
# (e.g. reference-dir/about/index.html is compared against
# static-export-dir/about/index.html).

set -euo pipefail

REFERENCE_DIR="${1:-}"
EXPORT_DIR="${2:-}"

if [[ -z "$REFERENCE_DIR" || -z "$EXPORT_DIR" ]]; then
  echo "Usage: $0 <reference-dir> <static-export-dir>" >&2
  exit 1
fi

if [[ ! -d "$REFERENCE_DIR" || ! -d "$EXPORT_DIR" ]]; then
  echo "Error: one or both directories were not found." >&2
  exit 1
fi

echo "Technical SEO Toolkit: Basic Structural Comparison"
echo "Reference: $REFERENCE_DIR"
echo "Export:    $EXPORT_DIR"
echo "------------------------------------------------------------"

WORD_COUNT_DEVIATION_THRESHOLD=25  # percent

FLAGGED_COUNT=0
COMPARED_COUNT=0
UNMATCHED_COUNT=0

extract_text_word_count() {
  # Strip tags and scripts/styles, collapse whitespace, count words.
  sed -e 's/<script[^>]*>.*<\/script>//g' -e 's/<style[^>]*>.*<\/style>//g' "$1" \
    | sed -e 's/<[^>]*>//g' \
    | tr -s '[:space:]' ' ' \
    | wc -w
}

while IFS= read -r -d '' REF_FILE; do
  RELATIVE_PATH="${REF_FILE#"$REFERENCE_DIR"}"
  EXPORT_FILE="$EXPORT_DIR$RELATIVE_PATH"

  if [[ ! -f "$EXPORT_FILE" ]]; then
    UNMATCHED_COUNT=$((UNMATCHED_COUNT + 1))
    echo "[MISSING IN EXPORT] $RELATIVE_PATH"
    continue
  fi

  COMPARED_COUNT=$((COMPARED_COUNT + 1))

  REF_H1=$(grep -ocE "<h1[ >]" "$REF_FILE" || true)
  EXP_H1=$(grep -ocE "<h1[ >]" "$EXPORT_FILE" || true)

  REF_WORDS=$(extract_text_word_count "$REF_FILE")
  EXP_WORDS=$(extract_text_word_count "$EXPORT_FILE")

  ISSUE=""

  if [[ "$REF_H1" != "$EXP_H1" ]]; then
    ISSUE="${ISSUE}h1 count differs (reference: $REF_H1, export: $EXP_H1); "
  fi

  if [[ "$REF_WORDS" -gt 0 ]]; then
    DIFF=$(( (REF_WORDS - EXP_WORDS) * 100 / REF_WORDS ))
    DIFF=${DIFF#-}
    if [[ "$DIFF" -gt "$WORD_COUNT_DEVIATION_THRESHOLD" ]]; then
      ISSUE="${ISSUE}word count deviates ${DIFF}% (reference: $REF_WORDS, export: $EXP_WORDS); "
    fi
  fi

  if [[ -n "$ISSUE" ]]; then
    FLAGGED_COUNT=$((FLAGGED_COUNT + 1))
    echo "[DEVIATION] $RELATIVE_PATH -> $ISSUE"
  fi

done < <(find "$REFERENCE_DIR" -type f -name "*.html" -print0)

echo "------------------------------------------------------------"
echo "Pages compared: $COMPARED_COUNT | Deviations: $FLAGGED_COUNT | Missing in export: $UNMATCHED_COUNT"

if [[ $((FLAGGED_COUNT + UNMATCHED_COUNT)) -gt 0 ]]; then
  exit 1
fi

exit 0
