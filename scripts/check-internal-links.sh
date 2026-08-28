#!/usr/bin/env bash
#
# check-internal-links.sh
#
# Performs a single-level internal link check on one page: fetches the page,
# extracts internal href values (same host as the input URL), and reports
# the HTTP status of each one. Intended as a lightweight first-pass check,
# not a full-site crawler.
#
# Usage:
#   ./check-internal-links.sh https://example.com/some-page
#
# Requirements:
#   curl

set -euo pipefail

if [ "$#" -ne 1 ]; then
    echo "Usage: $0 <page-url>" >&2
    exit 1
fi

page_url="$1"
host=$(echo "$page_url" | awk -F/ '{print $1"//"$3}')

body_file=$(mktemp)
trap 'rm -f "$body_file"' EXIT

echo "Internal Link Check Report"
echo "Page: $page_url"
echo "Host: $host"
echo "----------------------------------------"

http_status=$(curl -s -o "$body_file" -w "%{http_code}" --max-time 15 "$page_url")

if [ "$http_status" != "200" ]; then
    echo "Page is not reachable (HTTP $http_status)." >&2
    exit 2
fi

# Extract href values, keep only internal links (relative or same host), deduplicate.
links=$(grep -o 'href="[^"]*"' "$body_file" |
    sed 's/href="//; s/"$//' |
    grep -Ev '^(mailto:|tel:|javascript:|#)' |
    sort -u)

if [ -z "$links" ]; then
    echo "No internal links found on this page." >&2
    exit 3
fi

checked=0
broken=0

while IFS= read -r link; do
    case "$link" in
        http://*|https://*)
            [[ "$link" != "$host"* ]] && continue
            full_url="$link"
            ;;
        /*)
            full_url="${host}${link}"
            ;;
        *)
            continue
            ;;
    esac

    status=$(curl -s -o /dev/null -w "%{http_code}" --max-time 15 "$full_url" || echo "ERROR")
    checked=$((checked + 1))

    if [[ "$status" != 2* && "$status" != 3* ]]; then
        broken=$((broken + 1))
        echo "  BROKEN  $status  $full_url"
    else
        echo "  OK      $status  $full_url"
    fi
done <<< "$links"

echo "----------------------------------------"
echo "Checked: $checked internal link(s). Broken: $broken."

if [ "$broken" -gt 0 ]; then
    exit 4
fi

echo "Result: No broken internal links detected on this page."
