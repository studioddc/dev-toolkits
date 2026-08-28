#!/usr/bin/env bash
#
# check-redirect-chains.sh
#
# Follows the full redirect chain for a given URL and prints each hop with
# its HTTP status code. Useful for identifying redirect chains that are too
# long, redirect loops, or redirects that do not resolve to a final 200
# response, all of which affect Technical SEO and crawl efficiency.
#
# Usage:
#   ./check-redirect-chains.sh https://example.com/old-page
#
# Requirements:
#   curl (no paid APIs or external services required)

set -euo pipefail

MAX_HOPS=10

if [ "$#" -ne 1 ]; then
    echo "Usage: $0 <url>" >&2
    exit 1
fi

url="$1"
hop=1

echo "Redirect Chain Report"
echo "Start URL: $url"
echo "----------------------------------------"

while [ "$hop" -le "$MAX_HOPS" ]; do
    status_line=$(curl -s -o /dev/null -D - "$url" --max-time 15 | tr -d '\r' | head -n 1)
    status_code=$(echo "$status_line" | awk '{print $2}')

    echo "Hop $hop: $url -> HTTP $status_code"

    if [ -z "$status_code" ]; then
        echo "No response received. Stopping." >&2
        exit 2
    fi

    if [[ "$status_code" =~ ^3[0-9]{2}$ ]]; then
        next_url=$(curl -s -o /dev/null -D - "$url" --max-time 15 | tr -d '\r' | grep -i '^location:' | awk '{print $2}' | tail -n 1)

        if [ -z "$next_url" ]; then
            echo "Redirect status received but no Location header found. Stopping." >&2
            exit 2
        fi

        url="$next_url"
        hop=$((hop + 1))
        continue
    fi

    echo "----------------------------------------"

    if [[ "$status_code" =~ ^2[0-9]{2}$ ]]; then
        echo "Result: Redirect chain resolved successfully in $((hop - 1)) hop(s)."
        exit 0
    fi

    echo "Result: Chain ended on a non-success status code ($status_code)." >&2
    exit 3
done

echo "Result: Maximum hop limit ($MAX_HOPS) reached without resolving. Possible redirect loop." >&2
exit 4
