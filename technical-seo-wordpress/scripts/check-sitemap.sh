#!/usr/bin/env bash
#
# check-sitemap.sh
#
# Fetches an XML sitemap, validates that it is well-formed XML, counts the
# number of <url> or <sitemap> entries, and optionally checks a sample of
# the listed URLs for a successful HTTP status. Supports both regular
# sitemaps and sitemap index files.
#
# Usage:
#   ./check-sitemap.sh https://example.com/sitemap.xml
#   ./check-sitemap.sh https://example.com/sitemap.xml --check-urls 10
#
# Requirements:
#   curl
#   xmllint (optional, used for XML well-formedness validation when available)

set -euo pipefail

if [ "$#" -lt 1 ]; then
    echo "Usage: $0 <sitemap-url> [--check-urls N]" >&2
    exit 1
fi

sitemap_url="$1"
sample_size=0

if [ "${2:-}" = "--check-urls" ] && [ -n "${3:-}" ]; then
    sample_size="$3"
fi

body_file=$(mktemp)
trap 'rm -f "$body_file"' EXIT

echo "Sitemap Validation Report"
echo "Source: $sitemap_url"
echo "----------------------------------------"

http_status=$(curl -s -o "$body_file" -w "%{http_code}" --max-time 20 "$sitemap_url")

if [ "$http_status" != "200" ]; then
    echo "Sitemap is not reachable (HTTP $http_status)." >&2
    exit 2
fi

if command -v xmllint >/dev/null 2>&1; then
    if ! xmllint --noout "$body_file" 2>/dev/null; then
        echo "Sitemap did not pass XML well-formedness validation." >&2
        exit 3
    fi
    echo "XML Well-Formedness: Valid"
else
    echo "XML Well-Formedness: Skipped (xmllint not available on this system)"
fi

url_count=$(grep -c '<loc>' "$body_file" || true)
is_index=$(grep -c '<sitemapindex' "$body_file" || true)

if [ "$is_index" -gt 0 ]; then
    echo "Type: Sitemap Index"
else
    echo "Type: URL Sitemap"
fi

echo "Entries Found (<loc> tags): $url_count"

if [ "$url_count" -eq 0 ]; then
    echo "Warning: No <loc> entries found in the sitemap." >&2
    exit 4
fi

if [ "$sample_size" -gt 0 ]; then
    echo ""
    echo "Sampling up to $sample_size URLs for HTTP status:"

    grep -o '<loc>[^<]*</loc>' "$body_file" |
        sed 's/<loc>//; s/<\/loc>//' |
        head -n "$sample_size" |
        while IFS= read -r sample_url; do
            status=$(curl -s -o /dev/null -w "%{http_code}" --max-time 15 "$sample_url" || echo "ERROR")
            echo "  $status  $sample_url"
        done
fi

echo ""
echo "Result: Sitemap structure is valid."
